import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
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
        assetPath: 'assets/cat-money.png',
        title: 'Payday logged!',
        message: '${formatPeso(amount)} added to your money.',
        buttonLabel: 'Woohoo!',
        buttonColor: PoppyColors.yellow,
      );
    } else if (exceeded) {
      await showPoppyPopup(
        context,
        assetPath: 'assets/cat-empty-wallet.png',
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
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const PoppyMascotFrame(
                  assetPath: 'assets/cat-money.png',
                  size: 84,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Money',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      Text(
                        'Paydays & spending',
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
            const SizedBox(height: 10),
            PoppyCard(
              color: PoppyColors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              borderRadius: 24,
              child: Row(
                children: [
                  Expanded(
                    child: _CuteMoneyStat(
                      icon: Icons.savings_rounded,
                      badgeColor: PoppyColors.softYellow,
                      iconColor: PoppyColors.ink,
                      label: 'Money left',
                      value: formatPeso(store.moneyLeft),
                      valueColor: store.moneyLeft < 0
                          ? PoppyColors.red
                          : PoppyColors.ink,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 1.5,
                          height: 12,
                          color: PoppyColors.softPink,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 2),
                          child: Icon(
                            Icons.favorite_rounded,
                            size: 12,
                            color: PoppyColors.pink,
                          ),
                        ),
                        Container(
                          width: 1.5,
                          height: 12,
                          color: PoppyColors.softPink,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _CuteMoneyStat(
                      icon: Icons.account_balance_wallet_rounded,
                      badgeColor: PoppyColors.mint,
                      iconColor: PoppyColors.ink,
                      label: 'Free to use',
                      value: formatPeso(store.freeToUse),
                      valueColor: store.freeToUse < 0
                          ? PoppyColors.red
                          : PoppyColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PoppyCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 24,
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
                          selectedColor: PoppyColors.softYellow,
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
                          selectedColor: PoppyColors.softPink,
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
                      fillColor: PoppyColors.inputBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: PoppyColors.navBlue,
                          width: 1.8,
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
                      ),
                      child: Row(
                        children: [
                          const PoppyMascotFrame(
                            assetPath: 'assets/cat-empty-wallet.png',
                            size: 68,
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
                      fillColor: PoppyColors.inputBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: PoppyColors.navBlue,
                          width: 1.8,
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
                        color: PoppyColors.inputBg,
                        borderRadius: BorderRadius.circular(18),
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
                  const SizedBox(height: 22),
                  PoppyButton(
                    label: 'Log it',
                    color: PoppyColors.yellow,
                    textColor: PoppyColors.ink,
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

class _CuteMoneyStat extends StatelessWidget {
  const _CuteMoneyStat({
    required this.icon,
    required this.badgeColor,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final IconData icon;
  final Color badgeColor;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: badgeColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        color: PoppyColors.mutedInk,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: valueColor,
                        fontSize: 21,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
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
        height: 48,
        decoration: BoxDecoration(
          color: selected ? selectedColor : PoppyColors.inputBg,
          borderRadius: BorderRadius.circular(18),
          border: selected
              ? Border.all(color: PoppyColors.ink, width: 1.5)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: PoppyColors.ink),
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
