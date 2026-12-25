import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({
    super.key,
    required this.store,
    this.existingItem,
  });

  final PoppyStore store;
  final BuyItem? existingItem;

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  late ItemCategory _category;
  late BuyTiming _timing;
  String? _errorText;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    if (existing != null) {
      _nameController.text = existing.name;
      final isWhole =
          (existing.price - existing.price.truncateToDouble()).abs() < 0.005;
      _priceController.text = isWhole
          ? existing.price.toStringAsFixed(0)
          : existing.price.toStringAsFixed(2);
      _category = existing.category;
      _timing = existing.timing;
    } else {
      _category = ItemCategory.me;
      _timing = BuyTiming.thisPayday;
    }
    _priceController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  double? get _parsedPrice {
    final raw = _priceController.text.trim().replaceAll(',', '');
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  bool get _exceedsMoneyLeft {
    final price = _parsedPrice;
    if (price == null || price <= 0) return false;
    return price > widget.store.moneyLeft;
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final price = _parsedPrice;

    if (name.isEmpty) {
      setState(() => _errorText = 'Please enter an item name.');
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _errorText = 'Please enter a valid price.');
      return;
    }

    if (_isEditing) {
      await widget.store.updateItem(
        id: widget.existingItem!.id,
        name: name,
        price: price,
        category: _category,
        timing: _timing,
      );
    } else {
      await widget.store.addItem(
        name: name,
        price: price,
        category: _category,
        timing: _timing,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existingItem;
    if (existing == null) return;
    await widget.store.deleteItem(existing.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PoppySkyBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const PoppyMascotFrame(
                      assetPath: 'assets/cat-shopping-bag.png',
                      size: 62,
                      isCircle: true,
                      padding: 6,
                      ringColor: PoppyColors.white,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEditing ? 'Edit item' : 'Add item',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          Text(
                            'What are we eyeing?',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: PoppyColors.ink),
                          ),
                        ],
                      ),
                    ),
                    if (_isEditing)
                      IconButton(
                        onPressed: _delete,
                        tooltip: 'Delete item',
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: PoppyColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: PoppyColors.red,
                            size: 22,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                PoppyCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Item name',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.sentences,
                        style: Theme.of(context).textTheme.bodyLarge,
                        decoration:
                            _inputDecoration(hintText: 'e.g. Matcha whisk'),
                        onChanged: (_) {
                          if (_errorText != null) {
                            setState(() => _errorText = null);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Price',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _priceController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        style: Theme.of(context).textTheme.titleLarge,
                        decoration: _inputDecoration(
                          hintText: '0',
                          prefixText: '₱ ',
                        ),
                        onChanged: (_) {
                          if (_errorText != null) {
                            setState(() => _errorText = null);
                          }
                        },
                      ),
                      if (_exceedsMoneyLeft) ...[
                        const SizedBox(height: 14),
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
                                size: 48,
                                isCircle: true,
                                padding: 4,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Heads up! This exceeds your Money left (${formatPeso(widget.store.moneyLeft)}).',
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
                      const SizedBox(height: 18),
                      Text(
                        'Category',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: ItemCategory.values.map((cat) {
                          final selected = _category == cat;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: cat != ItemCategory.me ? 8 : 0,
                              ),
                              child: _SelectablePill(
                                label: cat.label,
                                icon: cat.icon,
                                selected: selected,
                                selectedColor: cat.chipColor,
                                onTap: () => setState(() => _category = cat),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'When',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: BuyTiming.values.map((timing) {
                          final selected = _timing == timing;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: timing == BuyTiming.thisPayday ? 10 : 0,
                              ),
                              child: _SelectablePill(
                                label: timing.label,
                                selected: selected,
                                selectedColor: timing == BuyTiming.thisPayday
                                    ? PoppyColors.softYellow
                                    : PoppyColors.softPink,
                                onTap: () => setState(() => _timing = timing),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      if (_errorText != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _errorText!,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            color: PoppyColors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: PoppyButton(
                        label: 'Cancel',
                        color: PoppyColors.white,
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
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: PoppyColors.ink,
      ),
      filled: true,
      fillColor: PoppyColors.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: PoppyColors.navBlue, width: 1.8),
      ),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? selectedColor : PoppyColors.inputBg,
          borderRadius: BorderRadius.circular(16),
          border: selected
              ? Border.all(color: PoppyColors.ink, width: 1.5)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: PoppyColors.ink),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: PoppyColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
