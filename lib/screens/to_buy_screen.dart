import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';
import 'add_item_screen.dart';

class ToBuyScreen extends StatelessWidget {
  const ToBuyScreen({super.key, required this.store});

  final PoppyStore store;

  Future<void> _openAddItem(BuildContext context, {BuyItem? item}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AddItemScreen(store: store, existingItem: item),
      ),
    );
  }

  Future<void> _handleToggle(BuildContext context, BuyItem item) async {
    final checkedNow = await store.toggleItemChecked(item.id);
    if (!context.mounted) return;
    if (checkedNow) {
      await showPoppyPopup(
        context,
        assetPath: 'assets/poppy-box.png',
        title: 'Got it!',
        message:
            '${item.name} (${formatPeso(item.price)}) checked off and logged as spent.',
        buttonLabel: 'Nice!',
        buttonColor: PoppyColors.pink,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = store.items;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Row(
              children: [
                const PoppyMascotFrame(
                  assetPath: 'assets/poppy-wave.png',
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
                        'To Buy',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      Text(
                        'Payday wishlist',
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
              children: [
                Expanded(
                  child: _SummaryPill(
                    label: 'Money left',
                    value: formatPeso(store.moneyLeft),
                    color: store.moneyLeft < 0
                        ? PoppyColors.softPink
                        : PoppyColors.yellow,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryPill(
                    label: 'To buy',
                    value: formatPeso(store.toBuyTotal),
                    color: PoppyColors.pink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: items.isEmpty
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
                              assetPath: 'assets/poppy-empty.png',
                              size: 132,
                              isCircle: false,
                              padding: 10,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Nothing to buy yet!',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tap "+ Add item" to start your payday list.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _BuyItemTile(
                        item: item,
                        onToggle: () => _handleToggle(context, item),
                        onTap: () => _openAddItem(context, item: item),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: PoppyButton(
              label: '+ Add item',
              color: PoppyColors.yellow,
              onPressed: () => _openAddItem(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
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

class _BuyItemTile extends StatelessWidget {
  const _BuyItemTile({
    required this.item,
    required this.onToggle,
    required this.onTap,
  });

  final BuyItem item;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PoppyCard(
      color: item.isChecked ? PoppyColors.softPink : PoppyColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 22,
      onTap: onTap,
      child: Row(
        children: [
          HeartCheckbox(
            checked: item.isChecked,
            onTap: onToggle,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: item.isChecked
                            ? TextDecoration.lineThrough
                            : null,
                        color: item.isChecked
                            ? PoppyColors.mutedInk
                            : PoppyColors.ink,
                      ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _TagChip(
                      label: item.category.label,
                      icon: item.category.icon,
                      color: item.category.chipColor,
                    ),
                    _TagChip(
                      label: item.timing.label,
                      color: item.timing == BuyTiming.thisPayday
                          ? PoppyColors.softYellow
                          : PoppyColors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatPeso(item.price),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color:
                      item.isChecked ? PoppyColors.mutedInk : PoppyColors.ink,
                ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: PoppyColors.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: PoppyColors.ink),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: PoppyColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
