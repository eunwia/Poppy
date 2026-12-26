import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

Future<void> showAddItemDialog(
  BuildContext context, {
  required PoppyStore store,
  BuyItem? existingItem,
  ItemCategory? initialCategory,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => AddItemDialog(
      store: store,
      existingItem: existingItem,
      initialCategory: initialCategory,
    ),
  );
}

class AddItemDialog extends StatefulWidget {
  const AddItemDialog({
    super.key,
    required this.store,
    this.existingItem,
    this.initialCategory,
  });

  final PoppyStore store;
  final BuyItem? existingItem;
  final ItemCategory? initialCategory;

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  late ItemCategory _category;
  late BuyTiming _timing;
  OnlinePlatform _platform = OnlinePlatform.shopee;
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
      _platform = existing.platform ?? OnlinePlatform.shopee;
    } else {
      _category = widget.initialCategory ?? ItemCategory.groceries;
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
        platform: _category == ItemCategory.onlineShopping ? _platform : null,
      );
    } else {
      await widget.store.addItem(
        name: name,
        price: price,
        category: _category,
        timing: _timing,
        platform: _category == ItemCategory.onlineShopping ? _platform : null,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existingItem;
    if (existing == null) return;
    final confirmed = await showPoppyConfirmDialog(
      context,
      title: 'Delete item?',
      message: 'Remove "${existing.name}" from your To Buy list?',
    );
    if (!confirmed || !mounted) return;
    await widget.store.deleteItem(existing.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: PoppyColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const PoppyMascotFrame(
                    assetPath: 'assets/cat-shopping-bag.png',
                    size: 62,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditing ? 'Edit item' : 'Add item',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(
                          'What are we eyeing?',
                          style: Theme.of(context).textTheme.bodyMedium,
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
              const SizedBox(height: 14),
              Text(
                'Item name',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: _inputDecoration(hintText: 'e.g. Matcha whisk'),
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
              ),
              const SizedBox(height: 14),
              Text(
                'Price',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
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
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: PoppyColors.softPink,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const PoppyMascotFrame(
                        assetPath: 'assets/cat-empty-wallet.png',
                        size: 54,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Heads up! This exceeds your Money left (${formatPeso(widget.store.moneyLeft)}).',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: PoppyColors.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                'Category',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<ItemCategory>(
                initialValue: _category,
                isExpanded: true,
                borderRadius: BorderRadius.circular(18),
                dropdownColor: PoppyColors.white,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: PoppyColors.ink,
                ),
                decoration: _inputDecoration(hintText: 'Select category'),
                items: ItemCategory.values.map((cat) {
                  return DropdownMenuItem<ItemCategory>(
                    value: cat,
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: cat.chipColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset(
                            cat.assetPath,
                            fit: BoxFit.contain,
                            cacheWidth: 128,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          cat.label,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              if (_category == ItemCategory.onlineShopping) ...[
                const SizedBox(height: 14),
                Text(
                  'Platform',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<OnlinePlatform>(
                  initialValue: _platform,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(18),
                  dropdownColor: PoppyColors.white,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: PoppyColors.ink,
                  ),
                  decoration: _inputDecoration(hintText: 'Select platform'),
                  items: OnlinePlatform.values.map((p) {
                    return DropdownMenuItem<OnlinePlatform>(
                      value: p,
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.asset(
                              p.assetPath,
                              width: 24,
                              height: 24,
                              fit: BoxFit.contain,
                              cacheWidth: 128,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            p.label,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _platform = value);
                    }
                  },
                ),
              ],
              const SizedBox(height: 14),
              Text(
                'When',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Row(
                children: BuyTiming.values.map((timing) {
                  final selected = _timing == timing;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: timing == BuyTiming.thisPayday ? 10 : 0,
                      ),
                      child: _TimingPill(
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
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: PoppyButton(
                      label: 'Cancel',
                      color: PoppyColors.inputBg,
                      textColor: PoppyColors.ink,
                      height: 48,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PoppyButton(
                      label: 'Save',
                      color: PoppyColors.yellow,
                      textColor: PoppyColors.ink,
                      height: 48,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ],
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

class _TimingPill extends StatelessWidget {
  const _TimingPill({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? selectedColor : PoppyColors.inputBg,
          borderRadius: BorderRadius.circular(16),
          border: selected
              ? Border.all(color: PoppyColors.ink, width: 1.5)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: PoppyColors.ink,
          ),
        ),
      ),
    );
  }
}
