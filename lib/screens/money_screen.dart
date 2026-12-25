import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

class MoneyScreen extends StatefulWidget {
  const MoneyScreen({super.key, required this.store});

  final PoppyStore store;

  @override
  State<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends State<MoneyScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  TransactionType _type = TransactionType.payday;
  DateTime _selectedDate = DateTime.now();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double? get _parsedAmount {
    final raw = _amountController.text.trim().replaceAll(',', '');
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  bool get _exceedsMoneyLeft {
    if (_type != TransactionType.spent) return false;
    final amount = _parsedAmount;
    if (amount == null || amount <= 0) return false;
    return amount > widget.store.moneyLeft;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _logIt() async {
    final amount = _parsedAmount;
    if (amount == null || amount <= 0) {
      setState(() => _errorText = 'Please enter a valid amount.');
      return;
    }

    final loggedType = _type;
    final exceeded = _exceedsMoneyLeft;

    await widget.store.addTransaction(
      type: loggedType,
      amount: amount,
      date: _selectedDate,
      note: _noteController.text.trim(),
    );

    _amountController.clear();
    _noteController.clear();
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    if (loggedType == TransactionType.payday) {
      await showPoppyPopup(
        context,
        assetPath: 'assets/poppy-money.png',
        title: 'Payday logged!',
        message: '${formatPeso(amount)} added to your money.',
        buttonLabel: 'Woohoo!',
        buttonColor: PoppyColors.yellow,
      );
    } else if (exceeded) {
      await showPoppyPopup(
        context,
        assetPath: 'assets/poppy-empty-wallet.png',
        title: 'Wallet alert!',
        message: 'You spent more than your Money left.',
        buttonLabel: 'Got it',
        buttonColor: PoppyColors.pink,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logged ${formatPeso(amount)} spent'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Money',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            Text(
              'Log paydays and spending',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MoneyStatCard(
                    label: 'Money left',
                    value: formatPeso(store.moneyLeft),
                    color: store.moneyLeft < 0
                        ? PoppyColors.softPink
                        : PoppyColors.yellow,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MoneyStatCard(
                    label: 'Free to use',
                    value: formatPeso(store.freeToUse),
                    color: store.freeToUse < 0
                        ? PoppyColors.softPink
                        : PoppyColors.mint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            PoppyCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _TypeToggleButton(
                          label: 'Payday',
                          icon: Icons.south_west_rounded,
                          selected: _type == TransactionType.payday,
                          selectedColor: PoppyColors.yellow,
                          onTap: () => setState(() {
                            _type = TransactionType.payday;
                            _errorText = null;
                          }),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TypeToggleButton(
                          label: 'Spent',
                          icon: Icons.north_east_rounded,
                          selected: _type == TransactionType.spent,
                          selectedColor: PoppyColors.pink,
                          onTap: () => setState(() {
                            _type = TransactionType.spent;
                            _errorText = null;
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Amount',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    style: Theme.of(context).textTheme.headlineMedium,
                    decoration: InputDecoration(
                      hintText: '0',
                      prefixText: '₱ ',
                      prefixStyle: Theme.of(context).textTheme.headlineMedium,
                      filled: true,
                      fillColor: PoppyColors.cream,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: PoppyColors.ink,
                          width: 2.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: PoppyColors.red,
                          width: 2.5,
                        ),
                      ),
                    ),
                    onChanged: (_) {
                      if (_errorText != null) {
                        setState(() => _errorText = null);
                      }
                    },
                  ),
                  if (_exceedsMoneyLeft) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: PoppyColors.softPink,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: PoppyColors.red, width: 2),
                      ),
                      child: Row(
                        children: [
                          const PoppyMascotFrame(
                            assetPath: 'assets/poppy-empty-wallet.png',
                            size: 50,
                            isCircle: true,
                            padding: 4,
                            borderWidth: 2,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This expense exceeds your Money left (${formatPeso(store.moneyLeft)}).',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: PoppyColors.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Note (optional)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteController,
                    textCapitalization: TextCapitalization.sentences,
                    style: Theme.of(context).textTheme.bodyLarge,
                    decoration: InputDecoration(
                      hintText: _type == TransactionType.payday
                          ? 'e.g. Dec 15 payday'
                          : 'e.g. Iced coffee',
                      filled: true,
                      fillColor: PoppyColors.cream,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: PoppyColors.ink,
                          width: 2.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: PoppyColors.red,
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Date',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: PoppyColors.cream,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: PoppyColors.ink, width: 2.2),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 20,
                            color: PoppyColors.ink,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              formatShortDate(_selectedDate),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: PoppyColors.mutedInk,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorText!,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        color: PoppyColors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  PoppyButton(
                    label: 'Log it',
                    color: _type == TransactionType.payday
                        ? PoppyColors.yellow
                        : PoppyColors.pink,
                    onPressed: _logIt,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoneyStatCard extends StatelessWidget {
  const _MoneyStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return PoppyCard(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: PoppyColors.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeToggleButton extends StatelessWidget {
  const _TypeToggleButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 50,
        decoration: BoxDecoration(
          color: selected ? selectedColor : PoppyColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: PoppyColors.ink, width: 2.3),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: PoppyColors.ink),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 16,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: PoppyColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
