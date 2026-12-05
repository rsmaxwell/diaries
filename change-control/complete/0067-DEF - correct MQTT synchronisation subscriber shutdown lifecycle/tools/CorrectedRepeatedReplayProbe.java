package com.rsmaxwell.diaries.responder.sync;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.rsmaxwell.diaries.responder.config.Config;
import com.rsmaxwell.diaries.responder.config.User;
import com.rsmaxwell.diaries.responder.repositoryImpl.*;
import com.rsmaxwell.diaries.responder.utilities.DiaryContext;
import com.rsmaxwell.diaries.responder.utilities.GetEntityManager;
import org.eclipse.paho.mqttv5.client.MqttConnectionOptions;
import org.eclipse.paho.mqttv5.common.MqttMessage;
import org.eclipse.paho.mqttv5.common.MqttSubscription;

/** Read-only comparison of actual retained replay with the database-derived projection. */
public final class CorrectedRepeatedReplayProbe {
    private static final String MANIFEST = "diaries/manifest";
    private static final List<String> FAMILIES = List.of("diaries", "pages", "fragments", "marquees", "images");
    private static final Map<String,Integer> BASELINE = Map.of("diaries",10,"pages",683,"fragments",2331,"marquees",2269,"images",85);

    public static void main(String[] args) {
        try {
            var config = Config.read(args[0]);
            int expected = Integer.parseInt(args[1]);
            int runs = Integer.parseInt(args[2]);
            require(runs == 50, "Exactly 50 consecutive cycles required");
            validateEndpoints(config);
            var errors = new AtomicInteger();
            Thread.setDefaultUncaughtExceptionHandler((thread, failure) -> {
                errors.incrementAndGet();
                System.err.println("Uncaught worker error: " + thread.getName());
                failure.printStackTrace();
            });
            java.util.logging.Logger.getLogger("org.eclipse.paho").addHandler(new java.util.logging.Handler() {
                @Override public void publish(java.util.logging.LogRecord record) {
                    if (record.getLevel().intValue() >= java.util.logging.Level.SEVERE.intValue()) {
                        errors.incrementAndGet();
                        System.err.println("Paho SEVERE: " + record.getSourceClassName() + "." + record.getSourceMethodName());
                        if (record.getThrown() != null) record.getThrown().printStackTrace();
                    }
                }
                @Override public void flush() { }
                @Override public void close() { }
            });
            var db = database(config);
            require(db.size() == expected, "Unexpected database baseline count");
            for (int cycle=1; cycle<=runs; cycle++) {
                long start = System.nanoTime();
                System.out.printf("CYCLE START %02d%n", cycle);
                verify(config, expected, db);
                var survivors = Thread.getAllStackTraces().keySet().stream()
                    .filter(t -> t.isAlive() && t.getName().contains("projection-"))
                    .map(Thread::getName).toList();
                require(survivors.isEmpty(), "Surviving temporary threads: " + survivors);
                require(errors.get()==0, "Unexpected asynchronous errors: " + errors.get());
                System.out.printf("CYCLE PASS %02d elapsedMs=%d topics=%d threads=0 errors=0%n", cycle,
                    TimeUnit.NANOSECONDS.toMillis(System.nanoTime()-start), expected);
            }
            require(database(config).equals(db), "Database baseline changed during repeated replay");
            require(errors.get()==0, "Unexpected asynchronous errors at final check");
            System.out.println("RESULT PASS REPEATEDREPLAY");
        } catch (Throwable failure) {
            failure.printStackTrace();
            System.err.println("RESULT FAIL REPEATEDREPLAY");
            System.exit(2);
        }
    }

    private static void require(boolean condition, String message) {
        if (!condition) throw new IllegalStateException(message);
    }

    private static MqttConnectionOptions options(User user, boolean subscriber) {
        var options = new MqttConnectionOptions();
        options.setUserName(user.getUsername());
        options.setPassword(user.getPassword().getBytes(StandardCharsets.UTF_8));
        options.setCleanStart(true);
        options.setAutomaticReconnect(false);
        if (subscriber) options.setReceiveMaximum(20);
        return options;
    }

    private static Map<String,String> database(Config config) throws Exception {
        var db = config.getDb();
        var props = new HashMap<String,String>();
        if (db.getAdditionalConnectionProperties() != null) props.putAll(db.getAdditionalConnectionProperties());
        props.put("hibernate.hbm2ddl.auto", "none");
        props.put("jakarta.persistence.schema-generation.database.action", "none");
        props.put("jakarta.persistence.schema-generation.scripts.action", "none");
        // PostgreSQL session default, in addition to the explicit read-only transaction below.
        props.put("hibernate.connection.options", "-c default_transaction_read_only=on");
        db.setAdditionalConnectionProperties(props);
        try (var factory = GetEntityManager.adminFactory(db); var em = factory.createEntityManager()) {
            var tx = em.getTransaction();
            tx.begin();
            try {
                em.createNativeQuery("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ, READ ONLY").executeUpdate();
                require("on".equals(String.valueOf(em.createNativeQuery("SHOW transaction_read_only").getSingleResult())), "Database transaction is not read-only");
                var context = new DiaryContext();
                context.setConfig(config);
                context.setEntityManagerFactory(factory);
                context.setEntityManager(em);
                context.setDiaries(config.getDiaries());
                context.setDiaryRepository(new DiaryRepositoryImpl(em));
                context.setPageRepository(new PageRepositoryImpl(em));
                context.setPersonRepository(new PersonRepositoryImpl(em));
                context.setFragmentRepository(new FragmentRepositoryImpl(em));
                context.setMarqueeRepository(new MarqueeRepositoryImpl(em));
                context.setImageRepository(new ImageRepositoryImpl(em));
                return new TreeMap<>(context.loadFromDatabase());
            } finally {
                if (tx.isActive()) tx.rollback();
            }
        }
    }

    private static void validateEndpoints(Config config) {
        require(Set.of("localhost","127.0.0.1").contains(config.getMqtt().getHost()) && config.getMqtt().getPort()==1883, "Not development broker");
        require(Set.of("localhost","127.0.0.1").contains(config.getDb().getHost()) && config.getDb().getPort()==5433, "Not development database");
    }

    private static void verify(Config config, int expected, Map<String,String> db) throws Exception {
        var received = new ConcurrentHashMap<String,String>();
        var live = new AtomicInteger();
        var callback = new SynchroniseCallback(received) {
            @Override public void messageArrived(String topic, MqttMessage message) {
                if (!topic.startsWith("diaries-sync/") && !message.isRetained()) live.incrementAndGet();
                super.messageArrived(topic, message);
            }
        };
        var mqtt = config.getMqtt();
        var suffix = UUID.randomUUID().toString();
        try (var pub = TemporaryMqttClient.open(mqtt.getServer(), "projection-pub-"+suffix, TemporaryMqttClient.DisconnectPolicy.GRACEFUL);
             var sub = TemporaryMqttClient.open(mqtt.getServer(), "projection-sub-"+suffix, TemporaryMqttClient.DisconnectPolicy.FORCED)) {
            var p = pub.client(); var s = sub.client();
            p.connect(options(mqtt.getUser(),false)).waitForCompletion(10000);
            s.setCallback(callback);
            s.connect(options(mqtt.getUser(),true)).waitForCompletion(10000);
            var filters = new ArrayList<>(List.of(Synchronise.SNAPSHOT_TOPIC_FILTERS));
            var barrier = s.subscribe(new MqttSubscription(callback.barrierFilter(),1));
            barrier.waitForCompletion(10000);
            require(barrier.getReasonCodes()!=null && barrier.getReasonCodes().length==1 && barrier.getReasonCodes()[0]==1,"Barrier SUBACK not QoS 1");
            for (String filter : filters) {
                var token = s.subscribe(new MqttSubscription(filter,1));
                token.waitForCompletion(10000);
                require(token.getReasonCodes()!=null && token.getReasonCodes().length==1 && token.getReasonCodes()[0]==1,"SUBACK not QoS 1: "+filter);
                callback.awaitDrained(p);
                System.out.printf("Drained %s: %d data topics%n", filter, received.size());
            }
        }
        require(live.get()==0,"Unexpected live data publication during read-only capture: "+live.get());
        var missing = new TreeSet<>(db.keySet()); missing.removeAll(received.keySet());
        var extra = new TreeSet<>(received.keySet()); extra.removeAll(db.keySet());
        var different = new TreeSet<String>();
        for (var entry : db.entrySet()) {
            if (received.containsKey(entry.getKey()) && !Objects.equals(entry.getValue(),received.get(entry.getKey()))) different.add(entry.getKey());
        }
        System.out.printf("Database=%d Broker=%d Missing=%d Extra=%d PayloadDifferences=%d LiveMessages=%d%n",db.size(),received.size(),missing.size(),extra.size(),different.size(),live.get());
        // Only topic names, not private diary text, are included in diagnostics.
        for (var group : List.of(missing,extra,different)) group.stream().limit(20).forEach(t -> System.out.println("Mismatch topic: "+t));
        require(db.size()==expected && received.size()==expected,"Unexpected data topic count");
        require(missing.isEmpty() && extra.isEmpty() && different.isEmpty(),"Database/broker projection mismatch");
        var counts = new TreeMap<String,Integer>();
        for (String family:FAMILIES) counts.put(family,0);
        for (String topic:received.keySet()) {
            var parts=topic.split("/",-1);
            if (parts.length==3 && parts[0].equals("diaries") && counts.containsKey(parts[1])) counts.merge(parts[1],1,Integer::sum);
        }
        System.out.println("Canonical counts: "+counts);
        require(counts.equals(BASELINE),"Canonical counts differ from C01 baseline");
        String manifest = readManifest(mqtt.getServer(), suffix);
        var mapper=new ObjectMapper();
        require(mapper.readTree(manifest).equals(mapper.valueToTree(Map.of("schemaVersion",1,"counts",counts))),"Manifest schema or counts mismatch");
        System.out.println("Manifest schema and counts: PASS");
    }
    /** Read the manifest using the Reader's existing read-only ACL, never publish with it. */
    private static String readManifest(String server, String suffix) throws Exception {
        var values = new HashMap<String,String>();
        // Same mode/local precedence as the Windows development wrappers. Only the
        // two required keys are retained; no credentials are printed or passed on argv.
        for (String file : List.of("development-infrastructure.env", "local.env")) {
            for (String line : Files.readAllLines(Path.of("config", "environments", file), StandardCharsets.UTF_8)) {
                int equals = line.indexOf('=');
                if (equals <= 0 || line.startsWith("#")) continue;
                String key = line.substring(0, equals);
                if (key.equals("DIARIES_READER_MQTT_USERNAME") || key.equals("DIARIES_READER_MQTT_PASSWORD")) {
                    values.put(key, line.substring(equals + 1));
                }
            }
        }
        var user = new User();
        user.setUsername(values.get("DIARIES_READER_MQTT_USERNAME"));
        user.setPassword(values.get("DIARIES_READER_MQTT_PASSWORD"));
        require("diaries-reader".equals(user.getUsername()), "Expected diaries-reader MQTT username");
        require(user.getPassword() != null && !user.getPassword().isBlank(), "Reader MQTT password not configured in local environment");
        var messages = new ArrayBlockingQueue<MqttMessage>(1);
        try (var reader = TemporaryMqttClient.open(server, "projection-manifest-"+suffix,
                TemporaryMqttClient.DisconnectPolicy.GRACEFUL)) {
            var client = reader.client();
            // Use the client-wide callback and plain subscription, as in Synchronise.
            // Paho 1.2.5's per-subscription listener overload assumes a subscription identifier.
            client.setCallback(new com.rsmaxwell.mqtt.rpc.common.Adapter() {
                @Override public void messageArrived(String topic, MqttMessage message) {
                    if (MANIFEST.equals(topic)) messages.offer(message);
                }
            });
            client.connect(options(user,true)).waitForCompletion(10000);
            var token = client.subscribe(new MqttSubscription(MANIFEST,1));
            token.waitForCompletion(10000);
            require(token.getReasonCodes()!=null && token.getReasonCodes().length==1
                    && token.getReasonCodes()[0]==1, "Manifest SUBACK not QoS 1");
            var message = messages.poll(10, TimeUnit.SECONDS);
            require(message != null, "Reader did not receive retained manifest within 10 seconds");
            require(message.isRetained(), "Reader manifest publication was not retained");
            require(message.getPayload()!=null && message.getPayload().length>0, "Retained manifest empty");
            System.out.println("Reader retained manifest received: PASS");
            return new String(message.getPayload(), StandardCharsets.UTF_8);
        }
    }
}
