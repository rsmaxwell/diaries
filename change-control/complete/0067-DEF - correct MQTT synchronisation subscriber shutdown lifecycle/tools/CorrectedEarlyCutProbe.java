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

/** Corrected helper test: reject only the disposable loopback socket. */
public final class CorrectedEarlyCutProbe {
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
    public static void main(String[] args) {
        try {
            require(args.length==1,"Expected config path");
            var config=Config.read(args[0]).getMqtt();
            require(Set.of("localhost","127.0.0.1").contains(config.getHost()) && config.getPort()==1883,"Local configuration only");
            String id="0067-corrected-cut-"+UUID.randomUUID();
            try (Relay relay=new Relay(config.getHost(),config.getPort(),true)) {
                var resource=TemporaryMqttClient.open(relay.uri(),id,TemporaryMqttClient.DisconnectPolicy.FORCED);
                try (resource) {
                    var sub=resource.client();
                    sub.setCallback(new SynchroniseCallback(new ConcurrentHashMap<String,String>()));
                    var opt=options(config.getUser(),true);
                    opt.setConnectionTimeout(5);
                    sub.connect(opt).waitForCompletion(10000);
                    throw new IllegalStateException("Unexpected successful connection");
                } catch (MqttException original) {
                    require(relay.accepted.await(1,TimeUnit.SECONDS) && relay.failure==null,"Relay rejection not established");
                    System.out.println("Expected connect failure: reason="+original.getReasonCode());
                    var failures=original.getSuppressed();
                    if (failures.length==0 && resource.pahoTerminated() && resource.controlTerminated()) {
                        System.out.println("RESULT INCONCLUSIVE EARLYCUT: worker race did not reproduce");
                        System.exit(3);
                    }
                    require(failures.length==1 && failures[0] instanceof MqttLifecycleException,"Expected suppressed lifecycle failure");
                    var failure=(MqttLifecycleException)failures[0];
                    boolean stuck=false;
                    for (var entry:Thread.getAllStackTraces().entrySet()) {
                        var thread=entry.getKey();
                        if (!thread.isAlive() || thread.isDaemon() || !thread.getName().equals("MQTT Con: "+id)) continue;
                        boolean receiver=false, connect=false;
                        for (var frame:entry.getValue()) {
                            receiver |= frame.getClassName().equals("org.eclipse.paho.mqttv5.client.internal.CommsReceiver") && frame.getMethodName().equals("start");
                            connect |= frame.getClassName().equals("org.eclipse.paho.mqttv5.client.internal.ClientComms$ConnectBG") && frame.getMethodName().equals("run");
                            System.out.println("    at "+frame);
                        }
                        stuck |= receiver && connect;
                    }
                    require(stuck,"R04 stack signature not established");
                    require(failure.clientId().equals(id) && failure.phase().equals("Paho termination") && !failure.pahoTerminated() && failure.controlTerminated() && !resource.pahoTerminated() && resource.controlTerminated(),"Unexpected lifecycle outcome");
                    require(failure.getCause()!=null && failure.getCause().getMessage().contains("close prohibited"),"Missing disposal prohibition");
                    require(failure.elapsedMillis()>=2900 && failure.elapsedMillis()<7000,"Unexpected cleanup duration");
                    original.printStackTrace(System.err);
                    System.out.println("CleanupMs="+failure.elapsedMillis()+" PahoTerminated=false ControlTerminated=true R04Stack=true CloseProhibited=true PrimaryPreserved=true");
                }
            }
            System.out.println("RESULT PASS EARLYCUT");
            System.exit(2);
        } catch(Throwable failure) {
            failure.printStackTrace(System.err);
            System.out.println("RESULT FAIL EARLYCUT");
            System.exit(1);
        }
    }
}
