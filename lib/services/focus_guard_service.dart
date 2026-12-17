import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Focus Guard: Android se khabar laata hai ke student ne app chhod di.
///
/// MainActivity.kt mein Android ka onUserLeaveHint() chalta hai jab student
/// Home button dabata hai ya Recents se doosri app kholta hai. Wo is channel pe
/// 'userLeftApp' bhejta hai. Screen band karna (power button) ya phone call
/// is mein nahi aata, is liye student phone lock kar ke kitaab se parh sakta hai.
class FocusGuardService {
  FocusGuardService._();
  static final FocusGuardService instance = FocusGuardService._();

  static const MethodChannel _channel = MethodChannel('smart_study/focus_guard');

  VoidCallback? _onLeftApp;

  /// Sirf Android phone pe kaam karta hai (Chrome pe nahi)
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Timer screen khulte hi sunna shuru
  void start(VoidCallback onLeftApp) {
    if (!isSupported) return;
    _onLeftApp = onLeftApp;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'userLeftApp') {
        _onLeftApp?.call();
      }
      return null;
    });
  }

  /// Timer screen band hote hi sunna band
  void stop() {
    _onLeftApp = null;
    if (isSupported) {
      _channel.setMethodCallHandler(null);
    }
  }
}
