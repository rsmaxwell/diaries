package com.rsmaxwell.diaries.responder.sync;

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
import org.eclipse.paho.mqttv5.common.MqttSubscription;
import com.rsmaxwell.diaries.responder.config.Config;
import com.rsmaxwell.diaries.responder.config.User;
import com.rsmaxwell.diaries.responder.sync.SynchroniseCallback;

/** Read-only retained replay through a disposable subscriber relay. */
public final class CorrectedReplayCutProbe {
    private static final AtomicInteger errors = new AtomicInteger();
    private static final AtomicInteger expectedNetworkErrors = new AtomicInteger();
    private static volatile String interruptedSubscriberId;
    private static final AtomicBoolean deliberateCut = new AtomicBoolean();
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
                "Only local development broker permitted");
        String suffix=UUID.randomUUID().toString();
        String subId="0067-replaycut-sub-"+suffix, pubId="0067-replaycut-pub-"+suffix;
        var topics=new ConcurrentHashMap<String,String>();
        var first=new CountDownLatch(1);
        var lost=new CountDownLatch(1);
        TemporaryMqttClient publisher, subscriber;
        try (Relay relay=new Relay(config.getHost(),config.getPort(),false)) {
            try (var pubResource=TemporaryMqttClient.open(config.getServer(),pubId,TemporaryMqttClient.DisconnectPolicy.GRACEFUL);
                 var subResource=TemporaryMqttClient.open(relay.uri(),subId,TemporaryMqttClient.DisconnectPolicy.FORCED)) {
                publisher=pubResource; subscriber=subResource;
                var pub=publisher.client(); var sub=subscriber.client();
                var callback=new SynchroniseCallback(topics) {
                    @Override public void messageArrived(String topic,MqttMessage message) {
                        super.messageArrived(topic,message);
                        if(topic.startsWith("diaries/diaries/") && message.isRetained() && deliberateCut.compareAndSet(false,true)) {
                            interruptedSubscriberId=subId;
                            relay.close(); first.countDown();
                        }
                    }
                    @Override public void disconnected(MqttDisconnectResponse response) {
                        super.disconnected(response); lost.countDown();
                    }
                };
                sub.setCallback(callback);
                pub.connect(options(config.getUser(),false)).waitForCompletion(10_000);
                sub.connect(options(config.getUser(),true)).waitForCompletion(10_000);
                subscribe(sub,callback.barrierFilter());
                try { subscribe(sub,"diaries/diaries/#"); }
                catch(MqttException e) { System.out.println("SUBACK interrupted: reason="+e.getReasonCode()); }
                require(first.await(10,TimeUnit.SECONDS),"No retained message before link cut");
                require(lost.await(10,TimeUnit.SECONDS),"No disconnect callback after link cut");
                boolean rejected=false;
                try { callback.awaitDrained(pub); }
                catch(IllegalStateException e) {
                    require("Snapshot connection was lost".equals(e.getMessage()),"Unexpected drain failure: "+e);
                    rejected=true;
                    System.out.println("Expected drain rejection: "+e.getMessage());
                }
                require(rejected && !sub.isConnected() && topics.size()>0 && topics.size()<2962 && relay.failure==null,
                        "Incomplete first branch was not explicitly rejected");
            }
            require(publisher.pahoTerminated() && publisher.controlTerminated() && subscriber.pahoTerminated() && subscriber.controlTerminated(),"Executor termination not established");
        }
        // Successful resource close verifies actual Paho disposal internally.
        Thread.sleep(500);
        var survivors=Thread.getAllStackTraces().keySet().stream().filter(t->t.isAlive() && (t.getName().contains(subId)||t.getName().contains(pubId))).map(Thread::getName).toList();
        require(survivors.isEmpty(),"Surviving temporary threads: "+survivors);
        System.out.printf("PartialTopics=%d SnapshotRejected=true BothClientsClosed=true TemporaryThreads=0%n",topics.size());
        int unexpected=errors.get()-expectedNetworkErrors.get();
        System.out.printf("ExpectedNetworkErrors=%d UnexpectedErrors=%d%n",expectedNetworkErrors.get(),unexpected);
        require(unexpected==0,"Unexpected asynchronous errors");
    }
    public static void main(String[] args) {
        // This is a disposable process; on a hung or failed cleanup, never force close
        // an active client. Terminate this diagnostic JVM, not another process.
        Thread watchdog=new Thread(() -> {
            try { Thread.sleep(90_000); } catch(InterruptedException e) { return; }
            System.err.println("RESULT TIMEOUT: diagnostic JVM exceeded 90 seconds");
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
                    if (deliberateCut.get()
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
            if(args.length!=1) throw new IllegalArgumentException("Usage: config");
            run(args[0]);
            System.out.println("RESULT PASS REPLAYCUT");

        } catch(Throwable e) {
            System.err.println("RESULT FAIL"); e.printStackTrace(); System.exit(1);
        }
    }
}
