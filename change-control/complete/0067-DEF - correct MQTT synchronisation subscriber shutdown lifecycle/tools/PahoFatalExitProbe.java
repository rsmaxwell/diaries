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

/** R09: disposable JVM only. No broker traffic, no database, no retained writes. */
public final class PahoFatalExitProbe {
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
    private static void run(String configPath) throws Exception {
        var config=Config.read(configPath).getMqtt();
        require(Set.of("localhost","127.0.0.1").contains(config.getHost()) && config.getPort()==1883,
                "Only local development configuration permitted");
        String id="0067-r09-sub-"+UUID.randomUUID();
        var executor=pool(id);
        try (Relay relay=new Relay(config.getHost(),config.getPort(),true)) {
            var sub=new MqttAsyncClient(relay.uri(),id,new MemoryPersistence(),null,executor);
            sub.setCallback(new SynchroniseCallback(new ConcurrentHashMap<String,String>()));
            var opt=options(config.getUser(),true);
            opt.setConnectionTimeout(5);
            boolean rejected=false;
            try { sub.connect(opt).waitForCompletion(10_000); }
            catch(MqttException e) {
                rejected=true;
                System.out.println("Expected connect failure: reason="+e.getReasonCode());
            }
            require(rejected && relay.accepted.await(1,TimeUnit.SECONDS) && relay.failure==null && !sub.isConnected(),
                    "Expected relay rejection not established");
            long start=System.nanoTime();
            executor.shutdown();
            if (!executor.awaitTermination(2,TimeUnit.SECONDS)) {
                System.out.println("Executor needed cancellation escalation");
                executor.shutdownNow();
                if (!executor.awaitTermination(1,TimeUnit.SECONDS)) {
                    boolean stuck=false;
                    for (var entry:Thread.getAllStackTraces().entrySet()) {
                        Thread t=entry.getKey();
                        if (!t.isAlive() || t.isDaemon() || !t.getName().equals("MQTT Con: "+id)) continue;
                        boolean receiver=false, connect=false;
                        for (var frame:entry.getValue()) {
                            receiver |= frame.getClassName().equals("org.eclipse.paho.mqttv5.client.internal.CommsReceiver") && frame.getMethodName().equals("start");
                            connect |= frame.getClassName().equals("org.eclipse.paho.mqttv5.client.internal.ClientComms$ConnectBG") && frame.getMethodName().equals("run");
                        }
                        System.err.println("Live non-daemon worker: "+t.getName()+" state="+t.getState());
                        for (var frame:entry.getValue()) System.err.println("    at "+frame);
                        stuck |= receiver && connect;
                    }
                    require(stuck,"Timeout occurred but R04 stack signature not established");
                    System.out.printf("R04Reproduced=true WaitMs=%d ExecutorTerminated=false CloseAttempted=false%n",elapsed(start));
                    throw new FatalLifecycleException("Executor termination not established; close prohibited");
                }
            }
            require(executor.isTerminated(),"Unsafe close attempted");
            sub.close();
            System.out.println("R04Reproduced=false ExecutorTerminated=true Closed=true");
        }
    }
    private static final class FatalLifecycleException extends IllegalStateException {
        FatalLifecycleException(String message) { super(message); }
    }
    public static void main(String[] args) {
        daemon("0067-r09-watchdog",()->{
            try { Thread.sleep(30_000); } catch(InterruptedException e) { return; }
            System.err.println("WATCHDOG HALT 124");
            Runtime.getRuntime().halt(124);
        });
        try {
            require(args.length==1,"Usage: PahoFatalExitProbe config");
            run(args[0]);
            System.out.println("RESULT INCONCLUSIVE R09: R04 did not reproduce");
            System.exit(3);
        } catch(FatalLifecycleException e) {
            // Mirrors Responder.main's generic Exception path. This is not the Responder itself.
            System.err.println("Unexpected error: "+e.getMessage());
            e.printStackTrace();
            System.out.println("R09 Intentional System.exit(2)");
            System.out.flush(); System.err.flush();
            System.exit(2);
        } catch(Throwable e) {
            System.err.println("RESULT FAIL R09: unexpected diagnostic failure");
            e.printStackTrace(); System.exit(1);
        }
    }
}
