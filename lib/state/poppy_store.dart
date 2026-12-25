import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/poppy_models.dart';

class PoppyStore extends ChangeNotifier {
  PoppyStore([this._prefs]);

  static const _itemsKey = 'poppy_buy_items_v1';
  static const _transactionsKey = 'poppy_transactions_v1';

  SharedPreferences? _prefs;
  bool _loaded = false;
  int _idCounter = 0;

  final List<BuyItem> _items = [];
  final List<MoneyTransaction> _transactions = [];

  bool get isLoaded => _loaded;
  List<BuyItem> get items => List.unmodifiable(_items);
  List<MoneyTransaction> get transactions => List.unmodifiable(_transactions);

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

    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    if (_prefs == null) return;
    await _prefs!.setString(
      _itemsKey,
      jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
    await _prefs!.setString(
      _transactionsKey,
      jsonEncode(_transactions.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addItem({
    required String name,
    required double price,
    required ItemCategory category,
    required BuyTiming timing,
  }) async {
    final item = BuyItem(
      id: _nextId('item'),
      name: name.trim(),
      price: price,
      category: category,
      timing: timing,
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
  }) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final existing = _items[index];
    final updated = existing.copyWith(
      name: name.trim(),
      price: price,
      category: category,
      timing: timing,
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
}
