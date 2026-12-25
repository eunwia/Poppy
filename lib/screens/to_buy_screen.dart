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
        assetPath: 'assets/cat-box.png',
        title: 'Got it!',
        message:
            '${item.name} (${formatPeso(item.price)}) checked off and logged as spent.',
        buttonLabel: 'Nice!',
        buttonColor: PoppyColors.yellow,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = store.items;
    final remainingCount = items.where((e) => !e.isChecked).length;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    const PoppyMascotFrame(
                      assetPath: 'assets/cat-wave.png',
                      size: 84,
                    ),
                    const SizedBox(width: 12),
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
                        child: _CuteHeaderStat(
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
                        child: _CuteHeaderStat(
                          icon: Icons.shopping_bag_rounded,
                          badgeColor: PoppyColors.softPink,
                          iconColor: PoppyColors.red,
                          label: 'To buy',
                          value: formatPeso(store.toBuyTotal),
                          valueColor: PoppyColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.pets_rounded,
                  size: 20,
                  color: PoppyColors.white,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    remainingCount == 1
                        ? '1 item left'
                        : '$remainingCount items left',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                PoppyFrostPill(
                  padding: const EdgeInsets.all(8),
                  borderRadius: 999,
                  onTap: () => _openAddItem(context),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: PoppyColors.ink,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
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
                              assetPath: 'assets/cat-empty.png',
                              size: 170,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Nothing to buy yet',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tap "+ Add item" below to start your payday list.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            PoppyButton(
                              label: '+ Add item',
                              color: PoppyColors.yellow,
                              onPressed: () => _openAddItem(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                    itemCount: items.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index == items.length) {
                        return _AddGoalFooterRow(
                          onTap: () => _openAddItem(context),
                        );
                      }
                      final item = items[index];
                      return _FinchBuyItemRow(
                        item: item,
                        onToggle: () => _handleToggle(context, item),
                        onTap: () => _openAddItem(context, item: item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _CuteHeaderStat extends StatelessWidget {
  const _CuteHeaderStat({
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
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: badgeColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 8),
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

class _FinchBuyItemRow extends StatelessWidget {
  const _FinchBuyItemRow({
    required this.item,
    required this.onToggle,
    required this.onTap,
  });

  final BuyItem item;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PoppyCard(
          color: PoppyColors.white,
          padding: EdgeInsets.zero,
          borderRadius: 16,
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Center(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: item.category.chipColor,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  item.category.icon,
                  size: 20,
                  color: PoppyColors.ink,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PoppyCard(
            color: item.isChecked
                ? PoppyColors.white.withValues(alpha: 0.75)
                : PoppyColors.white,
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            borderRadius: 18,
            onTap: onTap,
            child: Row(
              children: [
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
                      const SizedBox(height: 2),
                      Text(
                        '${item.category.label} · ${item.timing.label}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatPeso(item.price),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: item.isChecked
                            ? PoppyColors.mutedInk
                            : PoppyColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(width: 6),
                HeartCheckbox(
                  checked: item.isChecked,
                  onTap: onToggle,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AddGoalFooterRow extends StatelessWidget {
  const _AddGoalFooterRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            const Icon(
              Icons.add_rounded,
              color: PoppyColors.white,
              size: 24,
            ),
            const SizedBox(width: 14),
            Text(
              '+ Add item',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: PoppyColors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
