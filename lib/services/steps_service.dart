import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:permission_handler/permission_handler.dart';

/// Counts steps in real time from the phone's accelerometer.
///
/// We deliberately do NOT use the hardware step counter (TYPE_STEP_COUNTER):
/// on many phones (e.g. MediaTek) it only registers sustained outdoor walking
/// and batches its updates, so pacing around a room reads as zero. A simple
/// peak detector on the accelerometer responds to every step immediately and
/// works indoors and on any device that has an accelerometer.
class StepsService {
  /// Activity-recognition isn't required for the raw accelerometer, but we ask
  /// anyway so the OS shows the app as motion-aware. Never blocks counting.
  Future<bool> ensurePermission() async {
    try {
      final status = await Permission.activityRecognition.status;
      if (status.isGranted) return true;
      final result = await Permission.activityRecognition.request();
      return result.isGranted;
    } catch (_) {
      return false;
    }
  }

  Future<bool> get isPermanentlyDenied async {
    try {
      return await Permission.activityRecognition.isPermanentlyDenied;
    } catch (_) {
      return false;
    }
  }

  /// Emits `1` each time a real step is detected.
  ///
  /// This is an adaptive peak detector, the same shape of algorithm fitness
  /// apps use:
  ///  1. The acceleration magnitude (gravity already removed) is low-pass
  ///     smoothed to kill high-frequency jitter.
  ///  2. A slow-moving baseline tracks your resting signal, and the step
  ///     threshold floats a little above it, so it adapts to however softly or
  ///     firmly you walk, and to the phone sitting in a hand vs a pocket.
  ///  3. A step is counted when the smoothed signal rises through that
  ///     threshold, then the detector re-arms only once it falls back toward
  ///     the baseline (hysteresis), so one footfall is never counted twice.
  ///  4. A short refractory period caps the rate, which also soaks up the
  ///     rapid double-spikes a shake produces.
  ///
  /// It counts from the very first step, with no warm-up delay.
  Stream<int> get stepEvents {
    late final StreamController<int> controller;
    StreamSubscription? sub;

    const double smoothAlpha = 0.30; // low-pass on the raw magnitude
    const double baselineAlpha = 0.04; // how fast the resting baseline drifts
    const double rise = 0.9; // step must climb this far above the baseline
    const double floor = 1.2; // absolute minimum, ignores tiny desk jitter
    const int refractoryMs = 250; // max ~4 steps/sec; blocks shake double-hits

    var smoothed = 0.0;
    var baseline = 0.0;
    var armed = true;
    var lastStepMs = 0;
    var seeded = false;

    controller = StreamController<int>(
      onListen: () {
        sub = userAccelerometerEventStream(
          samplingPeriod: const Duration(milliseconds: 40),
        ).listen(
          (e) {
            final mag = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);

            // Seed the filters on the first sample so they don't ramp from 0.
            if (!seeded) {
              smoothed = mag;
              baseline = mag;
              seeded = true;
              return;
            }

            smoothed += smoothAlpha * (mag - smoothed);
            baseline += baselineAlpha * (smoothed - baseline);

            final threshold = baseline + rise;
            final now = DateTime.now().millisecondsSinceEpoch;

            if (armed &&
                smoothed > threshold &&
                smoothed > floor &&
                now - lastStepMs > refractoryMs) {
              armed = false;
              lastStepMs = now;
              controller.add(1);
            } else if (!armed && smoothed < baseline + rise * 0.5) {
              // Fell back toward rest: ready for the next step.
              armed = true;
            }
          },
          onError: controller.addError,
          cancelOnError: false,
        );
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }
}
