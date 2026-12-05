import 'package:flutter/services.dart';

/// Bridge to native Android. The home-screen widget launches MainActivity with
/// an "sos" action; we open the SOS confirmation screen (never auto-send).
class ShortcutChannel {
  static const _channel = MethodChannel('safesignal/shortcut');

  static Future<String?> initialAction() async {
    try {
      return await _channel.invokeMethod<String>('getInitialAction');
    } on MissingPluginException {
      return null; // not on Android / not wired yet
    }
  }

  static void listen(void Function(String action) onAction) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onAction') onAction(call.arguments as String);
    });
  }
}
