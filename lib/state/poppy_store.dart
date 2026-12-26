import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/poppy_models.dart';
import '../services/home_widget_service.dart';

class PoppyStore extends ChangeNotifier {
  PoppyStore([this._prefs]);

  static const _itemsKey = 'poppy_buy_items_v1';
  static const _archivedItemsKey = 'poppy_archived_items_v1';
  static const _transactionsKey = 'poppy_transactions_v1';
  static const _dayMoodsKey = 'poppy_day_moods_v1';
  static const _dayNotesKey = 'poppy_day_notes_v1';
  static const _dayPaydayTxKey = 'poppy_day_payday_tx_v1';
  static const _appLockEnabledKey = 'poppy_app_lock_enabled_v1';
  static const _appLockTypeKey = 'poppy_app_lock_type_v1';
  static const _appLockSecretKey = 'poppy_app_lock_secret_v1';
  static const _checklistSectionKey = 'poppy_checklist_widget_section_v1';

  SharedPreferences? _prefs;
  bool _loaded = false;
  int _idCounter = 0;

  bool _appLockEnabled = false;
  AppLockType _appLockType = AppLockType.pin;
  String? _appLockSecret;
  ChecklistWidgetSection _checklistWidgetSection =
      ChecklistWidgetSection.general;

  final List<BuyItem> _items = [];
  final List<BuyItem> _archivedItems = [];
  final List<MoneyTransaction> _transactions = [];
  final Map<String, DayMood> _dayMoods = {};
  final Map<String, String> _dayNotes = {};
  final Map<String, String> _dayPaydayTxIds = {};

  bool get isLoaded => _loaded;
  bool get isAppLockEnabled => _appLockEnabled && (_appLockSecret?.isNotEmpty ?? false);
  AppLockType get appLockType => _appLockType;
  int get appLockPinLength => _appLockSecret?.length ?? 4;
  ChecklistWidgetSection get checklistWidgetSection => _checklistWidgetSection;
  List<BuyItem> get items => List.unmodifiable(_items);
  List<BuyItem> get archivedItems => List.unmodifiable(_archivedItems);
  List<MoneyTransaction> get transactions => List.unmodifiable(_transactions);
  Map<String, DayMood> get dayMoods => Map.unmodifiable(_dayMoods);

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DayMood? moodForDate(DateTime date) => _dayMoods[dateKey(date)];
  String noteForDate(DateTime date) => _dayNotes[dateKey(date)] ?? '';

  double? paydayAmountForDate(DateTime date) {
    final txId = _dayPaydayTxIds[dateKey(date)];
    if (txId == null) return null;
    final idx = _transactions.indexWhere((t) => t.id == txId);
    if (idx == -1) return null;
    return _transactions[idx].amount;
  }

  double get totalPay => _transactions
      .where((t) => t.type == TransactionType.payday)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalSpent => _transactions
      .where((t) => t.type == TransactionType.spent)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get moneyLeft => totalPay - totalSpent;

  double get toBuyTotal => _items
      .where((item) => !item.isChecked && item.timing == BuyTiming.thisPayday)
      .fold(0.0, (sum, item) => sum + item.price);

  double get freeToUse => moneyLeft - toBuyTotal;

  String _nextId(String prefix) {
    _idCounter += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();

    final rawItems = _prefs!.getString(_itemsKey);
    if (rawItems != null && rawItems.isNotEmpty) {
      final decoded = jsonDecode(rawItems) as List<dynamic>;
      _items
        ..clear()
        ..addAll(
          decoded.map((e) => BuyItem.fromJson(e as Map<String, dynamic>)),
        );
    }

    final rawArchived = _prefs!.getString(_archivedItemsKey);
    if (rawArchived != null && rawArchived.isNotEmpty) {
      final decoded = jsonDecode(rawArchived) as List<dynamic>;
      _archivedItems
        ..clear()
        ..addAll(
          decoded.map((e) => BuyItem.fromJson(e as Map<String, dynamic>)),
        );
    }

    final rawTx = _prefs!.getString(_transactionsKey);
    if (rawTx != null && rawTx.isNotEmpty) {
      final decoded = jsonDecode(rawTx) as List<dynamic>;
      _transactions
        ..clear()
        ..addAll(
          decoded.map(
            (e) => MoneyTransaction.fromJson(e as Map<String, dynamic>),
          ),
        );
    }

    final rawMoods = _prefs!.getString(_dayMoodsKey);
    if (rawMoods != null && rawMoods.isNotEmpty) {
      final decoded = jsonDecode(rawMoods) as Map<String, dynamic>;
      _dayMoods
        ..clear()
        ..addAll(
          decoded.map((k, v) => MapEntry(k, DayMood.fromName(v as String?))),
        );
    }

    final rawNotes = _prefs!.getString(_dayNotesKey);
    if (rawNotes != null && rawNotes.isNotEmpty) {
      final decoded = jsonDecode(rawNotes) as Map<String, dynamic>;
      _dayNotes
        ..clear()
        ..addAll(
          decoded.map((k, v) => MapEntry(k, v as String? ?? '')),
        );
    }

    final rawPaydayTx = _prefs!.getString(_dayPaydayTxKey);
    if (rawPaydayTx != null && rawPaydayTx.isNotEmpty) {
      final decoded = jsonDecode(rawPaydayTx) as Map<String, dynamic>;
      _dayPaydayTxIds
        ..clear()
        ..addAll(
          decoded.map((k, v) => MapEntry(k, v as String? ?? '')),
        );
    }

    _appLockEnabled = _prefs?.getBool(_appLockEnabledKey) ?? false;
    _appLockType = AppLockType.fromName(_prefs?.getString(_appLockTypeKey));
    _appLockSecret = _prefs?.getString(_appLockSecretKey);
    _checklistWidgetSection = ChecklistWidgetSection.fromName(
      _prefs?.getString(_checklistSectionKey),
    );

    _loaded = true;
    notifyListeners();
    _syncHomeWidget();
  }

  void _syncHomeWidget() {
    final unchecked = _items.where((e) => !e.isChecked).toList();
    final sectionUnchecked = unchecked.where((e) {
      if (_checklistWidgetSection == ChecklistWidgetSection.onlineShopping) {
        return e.category == ItemCategory.onlineShopping;
      }
      return e.category != ItemCategory.onlineShopping;
    }).toList();
    final ordered = [
      ...sectionUnchecked.where((e) => e.timing == BuyTiming.thisPayday),
      ...sectionUnchecked.where((e) => e.timing == BuyTiming.later),
    ];
    final checklistPayload = ordered
        .take(4)
        .map((e) => {'name': e.name, 'price': formatPeso(e.price)})
        .toList();

    HomeWidgetService.updateWidget(
      moneyLeft: formatPeso(moneyLeft),
      toBuyTotal: formatPeso(toBuyTotal),
      itemsLeft: unchecked.length,
      checklistTitle: _checklistWidgetSection.widgetTitle,
      checklistCount: sectionUnchecked.length,
      checklistJson: jsonEncode(checklistPayload),
    );
  }

  Future<void> setChecklistWidgetSection(ChecklistWidgetSection section) async {
    if (_checklistWidgetSection == section) return;
    _checklistWidgetSection = section;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    if (_prefs == null) return;
    await _prefs!.setString(
      _itemsKey,
      jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
    await _prefs!.setString(
      _archivedItemsKey,
      jsonEncode(_archivedItems.map((e) => e.toJson()).toList()),
    );
    await _prefs!.setString(
      _transactionsKey,
      jsonEncode(_transactions.map((e) => e.toJson()).toList()),
    );
    await _prefs!.setString(
      _dayMoodsKey,
      jsonEncode(_dayMoods.map((k, v) => MapEntry(k, v.name))),
    );
    await _prefs!.setString(
      _dayNotesKey,
      jsonEncode(_dayNotes),
    );
    await _prefs!.setString(
      _dayPaydayTxKey,
      jsonEncode(_dayPaydayTxIds),
    );
    await _prefs!.setBool(_appLockEnabledKey, _appLockEnabled);
    await _prefs!.setString(_appLockTypeKey, _appLockType.name);
    await _prefs!.setString(
      _checklistSectionKey,
      _checklistWidgetSection.name,
    );
    if (_appLockSecret != null) {
      await _prefs!.setString(_appLockSecretKey, _appLockSecret!);
    } else {
      await _prefs!.remove(_appLockSecretKey);
    }
    _syncHomeWidget();
  }

  Future<void> setAppLock({
    required AppLockType type,
    required String secret,
  }) async {
    _appLockEnabled = true;
    _appLockType = type;
    _appLockSecret = secret;
    notifyListeners();
    await _persist();
  }

  Future<void> disableAppLock() async {
    _appLockEnabled = false;
    _appLockSecret = null;
    notifyListeners();
    await _persist();
  }

  bool verifyAppLock(String attempt) {
    if (!isAppLockEnabled) return true;
    return attempt == _appLockSecret;
  }

  Future<void> addItem({
    required String name,
    required double price,
    required ItemCategory category,
    required BuyTiming timing,
    OnlinePlatform? platform,
  }) async {
    final item = BuyItem(
      id: _nextId('item'),
      name: name.trim(),
      price: price,
      category: category,
      timing: timing,
      platform: category == ItemCategory.onlineShopping ? platform : null,
      createdAt: DateTime.now(),
    );
    _items.insert(0, item);
    notifyListeners();
    await _persist();
  }

  Future<void> updateItem({
    required String id,
    required String name,
    required double price,
    required ItemCategory category,
    required BuyTiming timing,
    OnlinePlatform? platform,
  }) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final existing = _items[index];
    final updated = existing.copyWith(
      name: name.trim(),
      price: price,
      category: category,
      timing: timing,
      platform: category == ItemCategory.onlineShopping ? platform : null,
      clearPlatform: category != ItemCategory.onlineShopping,
    );
    _items[index] = updated;

    // Keep linked spent entry in sync if item is already checked off.
    if (updated.isChecked && updated.linkedTransactionId != null) {
      final txIndex = _transactions.indexWhere(
        (t) => t.id == updated.linkedTransactionId,
      );
      if (txIndex != -1) {
        _transactions[txIndex] = _transactions[txIndex].copyWith(
          amount: updated.price,
          note: updated.name,
        );
      }
    }

    notifyListeners();
    await _persist();
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  /// Reorders a visible subset of items (e.g. This payday or Later) while
  /// preserving the relative positions of all other items in [_items].
  Future<void> reorderItems(
    List<BuyItem> subset,
    int oldIndex,
    int newIndex,
  ) async {
    if (oldIndex < 0 ||
        oldIndex >= subset.length ||
        newIndex < 0 ||
        newIndex >= subset.length ||
        oldIndex == newIndex) {
      return;
    }

    final reordered = List<BuyItem>.from(subset);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, moved);

    final subsetIds = subset.map((e) => e.id).toSet();
    var cursor = 0;
    for (var i = 0; i < _items.length; i++) {
      if (subsetIds.contains(_items[i].id)) {
        _items[i] = reordered[cursor++];
      }
    }

    notifyListeners();
    await _persist();
  }

  /// Archives all checked-off (bought) items into Item History with a timestamp.
  Future<int> archiveBoughtItems() async {
    final bought = _items.where((e) => e.isChecked).toList();
    if (bought.isEmpty) return 0;

    final now = DateTime.now();
    for (final item in bought.reversed) {
      _archivedItems.insert(0, item.copyWith(archivedAt: now));
    }
    _items.removeWhere((e) => e.isChecked);
    notifyListeners();
    await _persist();
    return bought.length;
  }

  /// Restores an archived item back into the active To Buy list.
  Future<void> unarchiveItem(String id) async {
    final index = _archivedItems.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final item = _archivedItems.removeAt(index);
    _items.insert(0, item.copyWith(clearArchivedAt: true));
    notifyListeners();
    await _persist();
  }

  /// Permanently removes an item from Item History.
  Future<void> deleteArchivedItem(String id) async {
    _archivedItems.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  /// Toggles an item's checked state.
  /// Returns `true` if the item was checked off, `false` if unchecked.
  Future<bool> toggleItemChecked(String id) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return false;

    final item = _items[index];
    if (!item.isChecked) {
      final tx = MoneyTransaction(
        id: _nextId('tx'),
        type: TransactionType.spent,
        amount: item.price,
        date: DateTime.now(),
        note: item.name,
        linkedItemId: item.id,
      );
      _transactions.insert(0, tx);
      _items[index] = item.copyWith(
        isChecked: true,
        linkedTransactionId: tx.id,
      );
      notifyListeners();
      await _persist();
      return true;
    } else {
      _transactions.removeWhere(
        (t) => t.id == item.linkedTransactionId || t.linkedItemId == item.id,
      );
      _items[index] = item.copyWith(
        isChecked: false,
        clearLinkedTransactionId: true,
      );
      notifyListeners();
      await _persist();
      return false;
    }
  }

  Future<void> addTransaction({
    required TransactionType type,
    required double amount,
    required DateTime date,
    String note = '',
  }) async {
    final tx = MoneyTransaction(
      id: _nextId('tx'),
      type: type,
      amount: amount,
      date: date,
      note: note.trim(),
    );
    _transactions.insert(0, tx);
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _persist();
  }

  Future<void> updateTransaction({
    required String id,
    required TransactionType type,
    required double amount,
    required DateTime date,
    String note = '',
  }) async {
    final index = _transactions.indexWhere((t) => t.id == id);
    if (index == -1) return;

    _transactions[index] = _transactions[index].copyWith(
      type: type,
      amount: amount,
      date: date,
      note: note.trim(),
    );
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _persist();
  }

  Future<void> deleteTransaction(String id) async {
    final txIndex = _transactions.indexWhere((t) => t.id == id);
    if (txIndex == -1) return;
    final tx = _transactions[txIndex];
    _transactions.removeAt(txIndex);

    // If this transaction came from checking off an item, uncheck that item.
    if (tx.linkedItemId != null) {
      final itemIndex = _items.indexWhere((e) => e.id == tx.linkedItemId);
      if (itemIndex != -1) {
        _items[itemIndex] = _items[itemIndex].copyWith(
          isChecked: false,
          clearLinkedTransactionId: true,
        );
      }
    }

    notifyListeners();
    await _persist();
  }

  Future<void> setDayMood(
    DateTime date,
    DayMood? mood, {
    String? note,
    double? paycheckAmount,
  }) async {
    final key = dateKey(date);
    final existingTxId = _dayPaydayTxIds[key];

    if (mood == null) {
      _dayMoods.remove(key);
      _dayNotes.remove(key);
      if (existingTxId != null) {
        _transactions.removeWhere((t) => t.id == existingTxId);
        _dayPaydayTxIds.remove(key);
      }
    } else {
      _dayMoods[key] = mood;
      final trimmed = note?.trim() ?? '';
      if (trimmed.isEmpty) {
        _dayNotes.remove(key);
      } else {
        _dayNotes[key] = trimmed;
      }

      if (mood == DayMood.payDay &&
          paycheckAmount != null &&
          paycheckAmount > 0) {
        final txNote = trimmed.isNotEmpty ? trimmed : 'Pay day';
        if (existingTxId != null) {
          final idx = _transactions.indexWhere((t) => t.id == existingTxId);
          if (idx != -1) {
            _transactions[idx] = _transactions[idx].copyWith(
              amount: paycheckAmount,
              note: txNote,
              date: date,
            );
          } else {
            final tx = MoneyTransaction(
              id: _nextId('tx'),
              type: TransactionType.payday,
              amount: paycheckAmount,
              date: date,
              note: txNote,
            );
            _transactions.insert(0, tx);
            _dayPaydayTxIds[key] = tx.id;
          }
        } else {
          final tx = MoneyTransaction(
            id: _nextId('tx'),
            type: TransactionType.payday,
            amount: paycheckAmount,
            date: date,
            note: txNote,
          );
          _transactions.insert(0, tx);
          _dayPaydayTxIds[key] = tx.id;
        }
        _transactions.sort((a, b) => b.date.compareTo(a.date));
      } else if (existingTxId != null) {
        _transactions.removeWhere((t) => t.id == existingTxId);
        _dayPaydayTxIds.remove(key);
      }
    }
    notifyListeners();
    await _persist();
  }
}
