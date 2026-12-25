import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

enum HistoryFilter {
  all('All'),
  inFlow('In'),
  outFlow('Out');

  const HistoryFilter(this.label);
  final String label;
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.store});

  final PoppyStore store;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryFilter _filter = HistoryFilter.all;

  List<MoneyTransaction> get _filteredTransactions {
    final all = widget.store.transactions;
    switch (_filter) {
      case HistoryFilter.all:
        return all;
      case HistoryFilter.inFlow:
        return all.where((t) => t.type == TransactionType.payday).toList();
      case HistoryFilter.outFlow:
        return all.where((t) => t.type == TransactionType.spent).toList();
    }
  }

  Future<void> _openEditTransaction(MoneyTransaction tx) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditTransactionSheet(
        store: widget.store,
        transaction: tx,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTransactions;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Row(
              children: [
                const PoppyMascotFrame(
                  assetPath: 'assets/poppy-notes.png',
                  size: 62,
                  isCircle: true,
                  padding: 6,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'History',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      Text(
                        'Money in & out',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: HistoryFilter.values.map((filter) {
                final selected = _filter == filter;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: filter != HistoryFilter.outFlow ? 10 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _filter = filter),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? PoppyColors.yellow : PoppyColors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: PoppyColors.ink,
                            width: 2.3,
                          ),
                          boxShadow: selected
                              ? const [
                                  BoxShadow(
                                    color: PoppyColors.ink,
                                    offset: Offset(0, 2.5),
                                    blurRadius: 0,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          filter.label,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 16,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: PoppyColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: PoppyCard(
                        color: PoppyColors.cream,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 28,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PoppyMascotFrame(
                              assetPath: 'assets/poppy-sleeping.png',
                              size: 132,
                              isCircle: false,
                              padding: 10,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No transactions yet',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Log a payday or check off an item to see it here.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
                      final isPayday = tx.type == TransactionType.payday;
                      final title = tx.note.isNotEmpty
                          ? tx.note
                          : (isPayday ? 'Payday' : 'Spent');

                      return PoppyCard(
                        color: PoppyColors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        borderRadius: 22,
                        onTap: () => _openEditTransaction(tx),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isPayday
                                    ? PoppyColors.yellow
                                    : PoppyColors.pink,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: PoppyColors.ink,
                                  width: 2.2,
                                ),
                              ),
                              child: Icon(
                                isPayday
                                    ? Icons.south_west_rounded
                                    : Icons.north_east_rounded,
                                color: PoppyColors.ink,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatShortDate(tx.date),
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${isPayday ? '+' : '-'}${formatPeso(tx.amount)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: isPayday
                                        ? PoppyColors.ink
                                        : PoppyColors.red,
                                  ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EditTransactionSheet extends StatefulWidget {
  const _EditTransactionSheet({
    required this.store,
    required this.transaction,
  });

  final PoppyStore store;
  final MoneyTransaction transaction;

  @override
  State<_EditTransactionSheet> createState() => _EditTransactionSheetState();
}

class _EditTransactionSheetState extends State<_EditTransactionSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late DateTime _date;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    final isWhole =
        (tx.amount - tx.amount.truncateToDouble()).abs() < 0.005;
    _amountController = TextEditingController(
      text: isWhole ? tx.amount.toStringAsFixed(0) : tx.amount.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: tx.note);
    _type = tx.type;
    _date = tx.date;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    final raw = _amountController.text.trim().replaceAll(',', '');
    final amount = double.tryParse(raw);
    if (amount == null || amount <= 0) {
      setState(() => _errorText = 'Please enter a valid amount.');
      return;
    }

    await widget.store.updateTransaction(
      id: widget.transaction.id,
      type: _type,
      amount: amount,
      date: _date,
      note: _noteController.text.trim(),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await widget.store.deleteTransaction(widget.transaction.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: PoppyColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: PoppyColors.ink, width: 3),
          left: BorderSide(color: PoppyColors.ink, width: 3),
          right: BorderSide(color: PoppyColors.ink, width: 3),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Edit entry',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  onPressed: _delete,
                  tooltip: 'Delete entry',
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: PoppyColors.softPink,
                      shape: BoxShape.circle,
                      border: Border.all(color: PoppyColors.ink, width: 2),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: PoppyColors.red,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: TransactionType.values.map((t) {
                final selected = _type == t;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: t == TransactionType.payday ? 10 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _type = t),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? (t == TransactionType.payday
                                  ? PoppyColors.yellow
                                  : PoppyColors.pink)
                              : PoppyColors.white,
                          borderRadius: BorderRadius.circular(999),
                          border:
                              Border.all(color: PoppyColors.ink, width: 2.2),
                        ),
                        child: Text(
                          t.label,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: PoppyColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(
                prefixText: '₱ ',
                labelText: 'Amount',
                filled: true,
                fillColor: PoppyColors.cream,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide:
                      const BorderSide(color: PoppyColors.ink, width: 2.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide:
                      const BorderSide(color: PoppyColors.red, width: 2.5),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Note',
                filled: true,
                fillColor: PoppyColors.cream,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide:
                      const BorderSide(color: PoppyColors.ink, width: 2.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide:
                      const BorderSide(color: PoppyColors.red, width: 2.5),
                ),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: PoppyColors.cream,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: PoppyColors.ink, width: 2.2),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      formatShortDate(_date),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  color: PoppyColors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: PoppyButton(
                    label: 'Cancel',
                    color: PoppyColors.white,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PoppyButton(
                    label: 'Save',
                    color: PoppyColors.yellow,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
