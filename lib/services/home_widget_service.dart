import 'package:flutter/services.dart';

/// Bridges live Pawket stats to the native home-screen widget.
class HomeWidgetService {
  HomeWidgetService._();

  static const MethodChannel _channel = MethodChannel('com.pawket.app/widget');

  /// Pushes the latest Money left, To buy total, and item count to the widget.
  static Future<void> updateWidget({
    required String moneyLeft,
    required String toBuyTotal,
    required int itemsLeft,
  }) async {
    try {
      await _channel.invokeMethod<void>('updateWidget', {
        'moneyLeft': moneyLeft,
        'toBuyTotal': toBuyTotal,
        'itemsLeft': itemsLeft,
      });
    } on MissingPluginException {
      // No native widget handler on web/desktop/widget-test environments.
    } on PlatformException {
      // Ignore transient platform channel errors during background sync.
    }
  }

  /// Asks Android (8+) to show the system "Add to Home screen" pin prompt.
  /// Returns true if the prompt was triggered, or false if unsupported.
  static Future<bool> requestPinWidget() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestPinWidget');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
