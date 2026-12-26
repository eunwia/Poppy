import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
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

  Future<bool> _confirmDeleteTransaction(
    BuildContext context,
    MoneyTransaction tx,
  ) {
    final isPayday = tx.type == TransactionType.payday;
    final title = tx.note.isNotEmpty
        ? tx.note
        : (isPayday ? 'Payday' : 'Spent');
    return showPoppyConfirmDialog(
      context,
      title: 'Delete entry?',
      message:
          'Remove "$title" (${formatPeso(tx.amount)}) from History? This will also update your balance.',
    );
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
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            child: Row(
              children: [
                const PoppyMascotFrame(
                  assetPath: 'assets/cat-notes.png',
                  size: 84,
                ),
                const SizedBox(width: 12),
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
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: PoppyColors.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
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
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? PoppyColors.white
                              : PoppyColors.frost,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color:
                                        PoppyColors.ink.withValues(alpha: 0.08),
                                    offset: const Offset(0, 3),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          filter.label,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 15,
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                      child: PoppyCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PoppyMascotFrame(
                              assetPath: 'assets/cat-sleeping.png',
                              size: 170,
                            ),
                            const SizedBox(height: 14),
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
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 22),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
                      final isPayday = tx.type == TransactionType.payday;
                      final title = tx.note.isNotEmpty
                          ? tx.note
                          : (isPayday ? 'Payday' : 'Spent');

                      return PoppySwipeToDelete(
                        itemKey: ValueKey('tx_${tx.id}'),
                        onConfirmDelete: () =>
                            _confirmDeleteTransaction(context, tx),
                        onDelete: () => widget.store.deleteTransaction(tx.id),
                        child: Row(
                          children: [
                            PoppyCard(
                              padding: EdgeInsets.zero,
                              borderRadius: 16,
                              onTap: () => _openEditTransaction(tx),
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: Center(
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: isPayday
                                          ? PoppyColors.softYellow
                                          : PoppyColors.softPink,
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      isPayday
                                          ? Icons.south_west_rounded
                                          : Icons.north_east_rounded,
                                      color: isPayday
                                          ? PoppyColors.ink
                                          : PoppyColors.red,
                                      size: 19,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: PoppyCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                borderRadius: 18,
                                onTap: () => _openEditTransaction(tx),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            formatShortDate(tx.date),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(fontSize: 12.5),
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
      text: isWhole
          ? tx.amount.toStringAsFixed(0)
          : tx.amount.toStringAsFixed(2),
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
    final tx = widget.transaction;
    final isPayday = tx.type == TransactionType.payday;
    final title = tx.note.isNotEmpty
        ? tx.note
        : (isPayday ? 'Payday' : 'Spent');
    final confirmed = await showPoppyConfirmDialog(
      context,
      title: 'Delete entry?',
      message:
          'Remove "$title" (${formatPeso(tx.amount)}) from History? This will also update your balance.',
    );
    if (!confirmed || !mounted) return;
    await widget.store.deleteTransaction(tx.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 22 + bottomInset),
      decoration: const BoxDecoration(
        color: PoppyColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                    decoration: const BoxDecoration(
                      color: PoppyColors.softPink,
                      shape: BoxShape.circle,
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
                                  ? PoppyColors.softYellow
                                  : PoppyColors.softPink)
                              : PoppyColors.inputBg,
                          borderRadius: BorderRadius.circular(16),
                          border: selected
                              ? Border.all(color: PoppyColors.ink, width: 1.5)
                              : null,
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
                fillColor: PoppyColors.inputBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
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
                fillColor: PoppyColors.inputBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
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
                  color: PoppyColors.inputBg,
                  borderRadius: BorderRadius.circular(18),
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
                    color: PoppyColors.inputBg,
                    textColor: PoppyColors.ink,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PoppyButton(
                    label: 'Save',
                    color: PoppyColors.yellow,
                    textColor: PoppyColors.ink,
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
