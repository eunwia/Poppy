import 'package:flutter/services.dart';

/// Bridges live Pawket stats and checklist items to the native home-screen widgets.
class HomeWidgetService {
  HomeWidgetService._();

  static const MethodChannel _channel = MethodChannel('com.pawket.app/widget');

  /// Pushes the latest Money left, To buy total, item count, and top checklist items.
  static Future<void> updateWidget({
    required String moneyLeft,
    required String toBuyTotal,
    required int itemsLeft,
    required String checklistTitle,
    required int checklistCount,
    required String checklistJson,
  }) async {
    try {
      await _channel.invokeMethod<void>('updateWidget', {
        'moneyLeft': moneyLeft,
        'toBuyTotal': toBuyTotal,
        'itemsLeft': itemsLeft,
        'checklistTitle': checklistTitle,
        'checklistCount': checklistCount,
        'checklistJson': checklistJson,
      });
    } on MissingPluginException {
      // No native widget handler on web/desktop/widget-test environments.
    } on PlatformException {
      // Ignore transient platform channel errors during background sync.
    }
  }

  /// Asks Android (8+) to show the system "Add to Home screen" pin prompt
  /// for [style] ('summary' or 'checklist'). Returns true if triggered.
  static Future<bool> requestPinWidget({String style = 'summary'}) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'requestPinWidget',
        {'style': style},
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
