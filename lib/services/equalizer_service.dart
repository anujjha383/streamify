import 'package:flutter/services.dart';

/// Thin bridge to a small native Android helper (added to MainActivity.kt)
/// that wraps android.media.audiofx.Equalizer and BassBoost. If the native
/// side isn't present for some reason, every call fails safely and the UI
/// shows "not available" instead of crashing.
class EqualizerService {
  static const _channel = MethodChannel('com.anuj.streamify/equalizer');

  static Future<bool> init(int audioSessionId) async {
    try {
      final ok = await _channel.invokeMethod<bool>('init', {
        'sessionId': audioSessionId,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<List<String>> getBandFrequencies() async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>('getBandFrequencies');
      return result?.map((e) => e.toString()).toList() ?? [];
    } catch (_) {
      return [];
    }
  }

  /// level is -1000..1000 (millibels), as reported by the native side's range.
  static Future<void> setBandLevel(int band, int level) async {
    try {
      await _channel.invokeMethod('setBandLevel', {'band': band, 'level': level});
    } catch (_) {}
  }

  /// strength is 0..1000.
  static Future<void> setBassBoost(int strength) async {
    try {
      await _channel.invokeMethod('setBassBoost', {'strength': strength});
    } catch (_) {}
  }

  static Future<void> setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod('setEnabled', {'enabled': enabled});
    } catch (_) {}
  }

  static Future<void> release() async {
    try {
      await _channel.invokeMethod('release');
    } catch (_) {}
  }
}
