package com.rsmaxwell.diaries.responder.sync;

import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

/** Controlled workers on the actual helper-owned executor, with production timing. */
public final class CorrectedWorkerTerminationProbe {
    static void require(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }
    static final class Operations implements TemporaryMqttClient.ClientOperations {
        ScheduledThreadPoolExecutor executor;
        volatile boolean disposed;
        public boolean connected() { return false; }
        public boolean disconnected() { return !disposed; }
        public boolean closed() { return disposed; }
        public void gracefulDisconnect(long ms) { throw new AssertionError("Unexpected disconnect"); }
        public void forcedDisconnect() { throw new AssertionError("Unexpected disconnect"); }
        public void dispose() {
            require(executor.isTerminated(), "Disposal before worker termination");
            disposed = true;
        }
    }
    public static void main(String[] args) throws Exception {
        require(args.length == 1 && java.util.Set.of("G01", "G02", "G03").contains(args[0]), "Invalid mode");
        String mode = args[0];
        var ops = new Operations();
        var resource = TemporaryMqttClient.open("0067-worker-" + mode,
                TemporaryMqttClient.DisconnectPolicy.FORCED,
                TemporaryMqttClient.DEFAULT_TIMING, executor -> { ops.executor = executor; return ops; });
        var entered = new CountDownLatch(1);
        var release = new CountDownLatch(1);
        var cancelled = new AtomicBoolean();
        var driverFailure = new AtomicReference<Throwable>();
        var caller = Thread.currentThread();
        ops.executor.execute(() -> {
            entered.countDown();
            for (;;) {
                try { release.await(); return; }
                catch (InterruptedException e) {
                    cancelled.set(true);
                    if (!mode.equals("G02")) return;
                }
            }
        });
        Thread driver = new Thread(() -> {
            try {
                long limit = System.nanoTime() + TimeUnit.SECONDS.toNanos(5);
                while (!ops.executor.isShutdown()) {
                    if (System.nanoTime() >= limit) throw new AssertionError("Shutdown never started");
                    Thread.sleep(1);
                }
                if (mode.equals("G01")) { Thread.sleep(350); release.countDown(); }
                if (mode.equals("G03")) { Thread.sleep(150); caller.interrupt(); }
            } catch (Throwable e) { driverFailure.set(e); release.countDown(); }
        }, "0067-worker-driver");
        driver.setDaemon(true);
        MqttLifecycleException failure = null;
        boolean interrupted;
        long elapsed;
        try {
            require(entered.await(5, TimeUnit.SECONDS), "Worker never entered");
            if (!mode.equals("G02")) driver.start();
            long start = System.nanoTime();
            try { resource.close(); } catch (MqttLifecycleException e) { failure = e; }
            elapsed = TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - start);
            interrupted = Thread.interrupted(); // capture restoration, clear for diagnostic joins only
            if (!mode.equals("G02")) { driver.join(6000); require(!driver.isAlive(), "Driver survived"); }
            require(driverFailure.get() == null, "Driver failed: " + driverFailure.get());
            boolean pahoDone = resource.pahoTerminated();
            boolean controlDone = resource.controlTerminated();
            require(controlDone, "Control executor survived");
            if (mode.equals("G01")) {
                require(failure == null && ops.disposed && pahoDone && !cancelled.get() && !interrupted,
                        "Delayed worker was not safely disposed");
                require(elapsed >= 350 && elapsed < 2000, "Unexpected delayed cleanup duration: " + elapsed);
            } else if (mode.equals("G02")) {
                require(failure != null && !ops.disposed && !pahoDone && cancelled.get() && !interrupted,
                        "Stubborn worker not safely rejected");
                require(failure.phase().equals("Paho termination") && !failure.pahoTerminated()
                        && failure.controlTerminated(), "Wrong failure classification");
                require(elapsed >= 2990 && elapsed < 5000, "Unexpected bounded cleanup duration: " + elapsed);
            } else {
                require(failure != null && !ops.disposed && pahoDone && cancelled.get() && interrupted,
                        "Interrupted cleanup not safely rejected");
                require(failure.getCause() instanceof InterruptedException, "Original interrupt not preserved");
                require(elapsed >= 140 && elapsed < 2000, "Unexpected interrupted cleanup duration: " + elapsed);
            }
            System.out.printf("Mode=%s CleanupMs=%d Disposed=%s PahoTerminated=%s ControlTerminated=%s CancellationObserved=%s InterruptRestored=%s%n",
                    mode, elapsed, ops.disposed, pahoDone, controlDone, cancelled.get(), interrupted);
            if (failure != null) failure.printStackTrace(System.out);
        } finally {
            // Release the synthetic stubborn worker only AFTER the observed outcome.
            // Never retry disposal of a failed resource.
            release.countDown();
            ops.executor.shutdownNow();
            require(ops.executor.awaitTermination(5, TimeUnit.SECONDS), "Synthetic worker survived release");
        }
        System.out.println("RESULT PASS " + mode);
        // Natural JVM exit is required; no System.exit on the successful test path.
    }
}
