import java.nio.charset.StandardCharsets;
import java.net.*;
import java.io.*;
import java.util.concurrent.atomic.AtomicBoolean;
import org.eclipse.paho.mqttv5.common.MqttException;
import org.eclipse.paho.mqttv5.common.MqttMessage;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.logging.*;
import org.eclipse.paho.mqttv5.client.*;
import org.eclipse.paho.mqttv5.client.persist.MemoryPersistence;
import org.eclipse.paho.mqttv5.common.MqttSubscription;
import com.rsmaxwell.diaries.responder.config.Config;
import com.rsmaxwell.diaries.responder.config.User;
import com.rsmaxwell.diaries.responder.sync.SynchroniseCallback;

/** Standalone diagnostic. No database, no retained writes, no RPC. */
public final class PahoLifecycleProbe {
    private static final String[] FILTERS = {
        "diaries/diaries/#", "diaries/pages/#", "diaries/fragments/#",
        "diaries/marquees/#", "diaries/images/#", "diaries/dates/#",
        "diaries/years/#", "diaries/people/#", "diaries/roles/#"
    };
    private static final AtomicInteger errors = new AtomicInteger();
    private static final AtomicInteger expectedNetworkErrors = new AtomicInteger();
    private static volatile String interruptedSubscriberId;
    private static final AtomicBoolean deliberateCut = new AtomicBoolean();
    private static long elapsed(long start) {
        return TimeUnit.NANOSECONDS.toMillis(System.nanoTime()-start);
    }
    private static ScheduledThreadPoolExecutor pool(String id) {
        AtomicInteger sequence = new AtomicInteger();
        var executor = new ScheduledThreadPoolExecutor(6, r -> {
            Thread t = new Thread(r, id+"-pool-"+sequence.incrementAndGet());
            t.setDaemon(false);
            return t;
        });
        executor.setExecuteExistingDelayedTasksAfterShutdownPolicy(false);
        executor.setContinueExistingPeriodicTasksAfterShutdownPolicy(false);
        executor.setRemoveOnCancelPolicy(true);
        return executor;
    }
    private static MqttConnectionOptions options(User user, boolean subscriber) {
        var o = new MqttConnectionOptions();
        o.setUserName(user.getUsername());
        o.setPassword(user.getPassword().getBytes(StandardCharsets.UTF_8));
        o.setCleanStart(true);
        o.setAutomaticReconnect(false);
        if (subscriber) o.setReceiveMaximum(20);
        return o;
    }
    private static void subscribe(MqttAsyncClient client, String topic) throws Exception {
        var token = client.subscribe(new MqttSubscription(topic,1));
        token.waitForCompletion(10_000);
        var codes = token.getReasonCodes();
        if (codes == null || codes.length != 1 || codes[0] != 1)
            throw new IllegalStateException("Unexpected SUBACK for "+topic+": "+Arrays.toString(codes));
    }
    private static void dumpTerminationState(String stage, ScheduledThreadPoolExecutor executor) {
        System.err.printf("===== %s =====%nPool: %s%n", stage, executor);
        Thread.getAllStackTraces().entrySet().stream()
            .sorted(Comparator.comparing(e -> e.getKey().getName()))
            .forEach(e -> {
                Thread t = e.getKey();
                System.err.printf("Thread %s id=%d state=%s daemon=%s%n",
                    t.getName(), t.threadId(), t.getState(), t.isDaemon());
                for (StackTraceElement frame : e.getValue())
                    System.err.println("    at " + frame);
            });
        System.err.println("===== end termination state =====");
    }
    private static void terminate(ScheduledThreadPoolExecutor executor) throws Exception {
        executor.shutdown();
        if (!executor.awaitTermination(2, TimeUnit.SECONDS)) {
            System.out.println("Executor needed cancellation escalation");
            dumpTerminationState("Before cancellation escalation", executor);
            executor.shutdownNow();
            if (!executor.awaitTermination(1, TimeUnit.SECONDS)) {
                dumpTerminationState("After cancellation timeout", executor);
                throw new IllegalStateException("Executor termination not established; close prohibited");
            }
        }
    }
    private static List<String> live(String id) {
        return Thread.getAllStackTraces().keySet().stream()
            .filter(t -> t.isAlive() && t.getName().contains(id))
            .map(Thread::getName).sorted().toList();
    }
    private static void run(String configPath, String mode, int expected) throws Exception {
        var config = Config.read(configPath).getMqtt();
        if (!Set.of("localhost", "127.0.0.1").contains(config.getHost()) || config.getPort()!=1883)
            throw new IllegalArgumentException("Only the local development broker is permitted");
        String suffix=UUID.randomUUID().toString();
        String subId="0067-probe-sub-"+suffix, pubId="0067-probe-pub-"+suffix;
        var pubPool=pool(pubId);
        var subPool=mode.equals("R03") ? pool(subId) : null;
        var pub=new MqttAsyncClient(config.getServer(), pubId, new MemoryPersistence(), null, pubPool);
        var sub=subPool==null ? new MqttAsyncClient(config.getServer(), subId, new MemoryPersistence())
            : new MqttAsyncClient(config.getServer(), subId, new MemoryPersistence(), null, subPool);
        var topics=new ConcurrentHashMap<String,String>();
        var callback=new SynchroniseCallback(topics);
        sub.setCallback(callback);
        long start=System.nanoTime();
        pub.connect(options(config.getUser(),false)).waitForCompletion(10_000);
        sub.connect(options(config.getUser(),true)).waitForCompletion(10_000);
        subscribe(sub, callback.barrierFilter());
        for (String branch:FILTERS) {
            subscribe(sub,branch);
            callback.awaitDrained(pub);
            System.out.printf("Drained %s: %d topics%n",branch,topics.size());
        }
        callback.awaitDrained(pub);
        if(topics.size()!=expected) throw new IllegalStateException("Unexpected retained count: "+topics.size());
        System.out.printf("ReplayMs=%d Topics=%d%n",elapsed(start),topics.size());
        // R01: exactly the original subscriber shutdown sequence, no inspection in between.
        // R03: same forced disconnect, then a dedicated-executor termination barrier.
        start=System.nanoTime();
        sub.disconnectForcibly(0,1000,false);
        long disconnectMs=elapsed(start);
        if(subPool!=null) terminate(subPool);
        long beforeCloseMs=elapsed(start);
        sub.close();
        long closeMs=elapsed(start);
        System.out.printf("SubscriberDisconnectMs=%d BeforeCloseMs=%d TotalCleanupMs=%d%n",
            disconnectMs,beforeCloseMs,closeMs);
        // Identical publisher cleanup for both modes, to isolate subscriber behaviour.
        pub.disconnectForcibly(0,1000,false);
        terminate(pubPool);
        pub.close();
        Thread.sleep(2000); // diagnostic observation AFTER close; not part of shutdown correction
        var subThreads=live(subId); var pubThreads=live(pubId);
        System.out.printf("SubscriberThreads=%s PublisherThreads=%s PahoErrors=%d%n",
            subThreads,pubThreads,errors.get());
        if(!subThreads.isEmpty() || !pubThreads.isEmpty() || errors.get()!=0)
            throw new IllegalStateException("Asynchronous error or surviving worker detected");
        System.out.println("RESULT PASS "+mode);
    }
    private static void require(boolean condition, String message) {
        if (!condition) throw new IllegalStateException(message);
    }
    /** Test-only loopback TCP relay. Closing it drops only this probe connection. */
    private static final class Relay implements AutoCloseable {
        final ServerSocket listener;
        final AtomicBoolean closed = new AtomicBoolean();
        final CountDownLatch accepted = new CountDownLatch(1);
        volatile Socket incoming, outgoing;
        volatile Throwable failure;
        final Thread acceptor;
        Relay(String host, int port, boolean reject) throws IOException {
            listener = new ServerSocket(0, 1, InetAddress.getByName("127.0.0.1"));
            acceptor = daemon("0067-relay-accept", () -> {
                try {
                    incoming = listener.accept();
                    accepted.countDown();
                    if (reject) { close(); return; }
                    outgoing = new Socket(host, port);
                    if (closed.get()) { closeSockets(); return; }
                    daemon("0067-relay-up", () -> copy(incoming, outgoing));
                    copy(outgoing, incoming);
                } catch (IOException e) { if (!closed.get()) failure=e; }
                finally { close(); }
            });
        }
        String uri() { return "tcp://127.0.0.1:" + listener.getLocalPort(); }
        void copy(Socket from, Socket to) {
            try { from.getInputStream().transferTo(to.getOutputStream()); }
            catch (IOException e) { if (!closed.get()) failure=e; }
            finally { close(); }
        }
        void closeSockets() {
            for (Socket s : new Socket[]{incoming,outgoing}) if (s!=null)
                try { s.close(); } catch(IOException ignored) { }
        }
        public void close() {
            closed.set(true);
            try { listener.close(); } catch(IOException ignored) { }
            closeSockets();
        }
    }
    private static Thread daemon(String name, Runnable task) {
        Thread t=new Thread(task,name); t.setDaemon(true); t.start(); return t;
    }
    /** A task whose completion is controlled independently of Paho cancellation. */
    private static final class HeldWorker {
        final CountDownLatch started=new CountDownLatch(1), release=new CountDownLatch(1);
        final CountDownLatch finished=new CountDownLatch(1);
        HeldWorker(ScheduledThreadPoolExecutor executor) throws InterruptedException {
            executor.execute(() -> {
                started.countDown();
                try {
                    while (true) {
                        try { release.await(); break; }
                        catch (InterruptedException ignored) { /* deliberately resist cancellation */ }
                    }
                } finally { finished.countDown(); }
            });
            require(started.await(2,TimeUnit.SECONDS), "Held worker did not start");
        }
    }
    private static void terminateInterruptibly(ScheduledThreadPoolExecutor executor) throws Exception {
        try { terminate(executor); }
        catch (InterruptedException e) { Thread.currentThread().interrupt(); throw e; }
    }
    private static void safeClose(MqttAsyncClient client, ScheduledThreadPoolExecutor executor) throws Exception {
        require(executor.isTerminated(), "Unsafe close attempted");
        client.close();
    }
    private static void disconnect(MqttAsyncClient client) throws Exception {
        if(client.isConnected()) client.disconnectForcibly(0,1000,false);
    }
    private static void adverse(String configPath, String mode, int expected) throws Exception {
        var config=Config.read(configPath).getMqtt();
        require(Set.of("localhost","127.0.0.1").contains(config.getHost()) && config.getPort()==1883,
                "Only local development broker permitted");
        String suffix=UUID.randomUUID().toString();
        String subId="0067-probe-sub-"+suffix, pubId="0067-probe-pub-"+suffix;
        var subPool=pool(subId);
        var pubPool=pool(pubId);
        var topics=new ConcurrentHashMap<String,String>();
        boolean network=mode.equals("R04") || mode.equals("R05");
        try (Relay relay=network ? new Relay(config.getHost(),config.getPort(),mode.equals("R04")) : null) {
            var sub=new MqttAsyncClient(network ? relay.uri() : config.getServer(),subId,new MemoryPersistence(),null,subPool);
            var pub=new MqttAsyncClient(config.getServer(),pubId,new MemoryPersistence(),null,pubPool);
            var first=new CountDownLatch(1);
            var lost=new CountDownLatch(1);
            var callback=new SynchroniseCallback(topics) {
                @Override public void messageArrived(String topic,MqttMessage message) {
                    super.messageArrived(topic,message);
                    if(mode.equals("R05") && topic.startsWith("diaries/") && first.getCount()!=0) {
                        interruptedSubscriberId = subId;
                        deliberateCut.set(true);
                        relay.close(); first.countDown();
                    }
                }
                @Override public void disconnected(MqttDisconnectResponse response) {
                    super.disconnected(response); lost.countDown();
                }
            };
            sub.setCallback(callback);
            var opt=options(config.getUser(),true);
            opt.setConnectionTimeout(5);
            if(mode.equals("R04")) {
                boolean rejected=false;
                try { sub.connect(opt).waitForCompletion(10_000); }
                catch(MqttException e) { rejected=true; System.out.println("Expected connect failure: reason="+e.getReasonCode()); }
                require(rejected && relay.accepted.await(1,TimeUnit.SECONDS) && relay.failure==null && !sub.isConnected(),"Expected relay rejection not established");
                terminateInterruptibly(subPool); safeClose(sub,subPool);
                System.out.println("ConnectionRejected=true ExecutorTerminated=true Closed=true");
            } else {
                pub.connect(options(config.getUser(),false)).waitForCompletion(10_000);
                sub.connect(opt).waitForCompletion(10_000);
                subscribe(sub,callback.barrierFilter());
                if(mode.equals("R05")) {
                    try { subscribe(sub,FILTERS[0]); }
                    catch(MqttException e) { System.out.println("SUBACK interrupted: reason="+e.getReasonCode()); }
                    require(first.await(10,TimeUnit.SECONDS),"No retained message before link cut");
                    require(lost.await(10,TimeUnit.SECONDS),"No disconnect callback after link cut");
                    boolean rejected=false;
                    try { callback.awaitDrained(pub); }
                    catch(IllegalStateException e) {
                        require("Snapshot connection was lost".equals(e.getMessage()),"Unexpected drain failure: "+e);
                        rejected=true;
                    }
                    require(rejected && !sub.isConnected() && topics.size()>0 && topics.size()<expected,
                            "Incomplete replay was not explicitly rejected");
                    terminateInterruptibly(subPool); safeClose(sub,subPool);
                    System.out.printf("PartialTopics=%d SnapshotRejected=true ExecutorTerminated=true Closed=true%n",topics.size());
                } else {
                    for(String branch:FILTERS) { subscribe(sub,branch); callback.awaitDrained(pub); }
                    callback.awaitDrained(pub);
                    require(topics.size()==expected,"Unexpected snapshot count: "+topics.size());
                    disconnect(sub);
                    // Extra test task, not an artificially suspended Paho internal thread.
                    HeldWorker held=new HeldWorker(subPool);
                    long start=System.nanoTime();
                    boolean blocked=false;
                    Thread waiter=Thread.currentThread();
                    Thread trigger=null;
                    try {
                        if(mode.equals("R06")) trigger=daemon("0067-release",()->{
                            try { Thread.sleep(350); } catch(InterruptedException ignored) { }
                            held.release.countDown();
                        });
                        if(mode.equals("R08")) trigger=daemon("0067-interrupt",()->{
                            try { Thread.sleep(150); } catch(InterruptedException ignored) { }
                            waiter.interrupt();
                        });
                        try { terminateInterruptibly(subPool); }
                        catch(InterruptedException e) {
                            require(mode.equals("R08") && Thread.currentThread().isInterrupted(),"Unexpected/lost interrupt");
                            blocked=true;
                            System.out.println("InterruptPreserved=true");
                            Thread.interrupted(); // test driver only: clear for later recovery
                        } catch(IllegalStateException e) {
                            require(mode.equals("R07") && e.getMessage().contains("close prohibited"),"Unexpected termination failure: "+e);
                            blocked=true;
                        }
                        long ms=elapsed(start);
                        if(mode.equals("R06")) {
                            require(!blocked && held.finished.getCount()==0 && subPool.isTerminated(),"Delayed task not terminated");
                            require(ms>=250,"Termination wait returned unexpectedly early");
                            safeClose(sub,subPool);
                            System.out.printf("DelayedWorkerWaitMs=%d ExecutorTerminated=true Closed=true%n",ms);
                        } else {
                            require(blocked && !subPool.isTerminated() && held.finished.getCount()!=0,"Failure path did not retain active task");
                            require(!sub.isConnected(),"Client unexpectedly connected");
                            if(mode.equals("R07")) require(ms>=2900 && ms<5000,"Unexpected wait budget: "+ms);
                            System.out.printf("WaitMs=%d CloseWithLiveWorker=false ExpectedFailure=true%n",ms);
                        }
                    } finally { held.release.countDown(); }
                    if(trigger!=null) trigger.join(2000);
                    if(!mode.equals("R06")) {
                        terminateInterruptibly(subPool); safeClose(sub,subPool);
                        System.out.println("RecoveryExecutorTerminated=true ClosedAfterRelease=true");
                    }
                }
            }
            disconnect(pub); terminateInterruptibly(pubPool); safeClose(pub,pubPool);
        }
        Thread.sleep(2000);
        var subThreads=live(subId); var pubThreads=live(pubId);
        System.out.printf("SubscriberThreads=%s PublisherThreads=%s PahoErrors=%d%n",subThreads,pubThreads,errors.get());
        System.out.printf("ExpectedNetworkErrors=%d UnexpectedErrors=%d%n",
            expectedNetworkErrors.get(), errors.get()-expectedNetworkErrors.get());
        require(subThreads.isEmpty() && pubThreads.isEmpty() && errors.get()==expectedNetworkErrors.get(),
            "Unexpected asynchronous error or surviving worker detected");
        System.out.println("RESULT PASS "+mode);
    }
    public static void main(String[] args) {
        // This is a disposable process; on a hung or failed cleanup, never force close
        // an active client. Terminate this diagnostic JVM, not another process.
        Thread watchdog=new Thread(() -> {
            try { Thread.sleep(240_000); } catch(InterruptedException e) { return; }
            System.err.println("RESULT TIMEOUT: diagnostic JVM exceeded 240 seconds");
            Runtime.getRuntime().halt(124);
        }, "0067-watchdog");
        watchdog.setDaemon(true); watchdog.start();
        Thread.setDefaultUncaughtExceptionHandler((t,e)->{
            errors.incrementAndGet();
            System.err.println("Uncaught worker error: "+t.getName()); e.printStackTrace();
        });
        Logger logger=Logger.getLogger("org.eclipse.paho");
        logger.addHandler(new Handler() {
            @Override public void publish(LogRecord r) {
                if(r.getLevel().intValue()>=Level.SEVERE.intValue()) {
                    errors.incrementAndGet();
                    // Only classify the exact observed R05 network error, on the
                    // deliberately interrupted subscriber, after the cut was initiated.
                    Throwable cause = r.getThrown();
                    String id = interruptedSubscriberId;
                    if (args.length == 3 && "R05".equals(args[1]) && deliberateCut.get()
                            && id != null && Thread.currentThread().getName().equals("MQTT Snd: " + id)
                            && "org.eclipse.paho.mqttv5.client.internal.CommsSender".equals(r.getSourceClassName())
                            && "handleRunException".equals(r.getSourceMethodName())
                            && cause instanceof SocketException && "Socket closed".equals(cause.getMessage())
                            && cause.getCause() == null && cause.getSuppressed().length == 0) {
                        expectedNetworkErrors.incrementAndGet();
                        System.err.println("R05 expected network error (deliberate subscriber link cut)");
                    }
                    System.err.println("Paho SEVERE: "+r.getSourceClassName()+"."+r.getSourceMethodName());
                    if(r.getThrown()!=null) r.getThrown().printStackTrace();
                }
            }
            @Override public void flush() {}
            @Override public void close() {}
        });
        try {
            if(args.length!=3 || !Set.of("R01","R03","R04","R05","R06","R07","R08").contains(args[1]))
                throw new IllegalArgumentException("Usage: config R01|R03|R04|R05|R06|R07|R08 expectedTopics");
            if(Set.of("R01","R03").contains(args[1])) run(args[0],args[1],Integer.parseInt(args[2]));
            else adverse(args[0],args[1],Integer.parseInt(args[2]));
            System.exit(0);
        } catch(Throwable e) {
            System.err.println("RESULT FAIL"); e.printStackTrace(); System.exit(1);
        }
    }
}
