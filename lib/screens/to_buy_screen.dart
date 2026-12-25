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
    await showAddItemDialog(context, store: store, existingItem: item);
  }

  Future<void> _openItemHistory(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemHistorySheet(store: store),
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

  Future<void> _handleArchive(BuildContext context) async {
    final count = await store.archiveBoughtItems();
    if (!context.mounted || count == 0) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count == 1
              ? 'Archived 1 item to Item history'
              : 'Archived $count items to Item history',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = store.items;
    final uncheckedItems = items.where((e) => !e.isChecked).toList();
    final boughtItems = items.where((e) => e.isChecked).toList();
    final remainingCount = uncheckedItems.length;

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
                    PoppyFrostPill(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      borderRadius: 18,
                      onTap: () => _openItemHistory(context),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.inventory_2_rounded,
                            size: 16,
                            color: PoppyColors.ink,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Item history',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: PoppyColors.ink,
                                    ),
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
                : ListView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                    children: [
                      for (final item in uncheckedItems) ...[
                        _FinchBuyItemRow(
                          item: item,
                          onToggle: () => _handleToggle(context, item),
                          onTap: () => _openAddItem(context, item: item),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _AddGoalFooterRow(
                        onTap: () => _openAddItem(context),
                      ),
                      if (boughtItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(
                              Icons.shopping_bag_rounded,
                              size: 18,
                              color: PoppyColors.white,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Already bought (${boughtItems.length})',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _handleArchive(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: PoppyColors.yellow,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.archive_rounded,
                                      size: 15,
                                      color: PoppyColors.ink,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Archive list',
                                      style: TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: PoppyColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final item in boughtItems) ...[
                          _FinchBuyItemRow(
                            item: item,
                            onToggle: () => _handleToggle(context, item),
                            onTap: () => _openAddItem(context, item: item),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ItemHistorySheet extends StatelessWidget {
  const _ItemHistorySheet({required this.store});

  final PoppyStore store;

  @override
  Widget build(BuildContext context) {
    final archived = store.archivedItems;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: const BoxDecoration(
        color: PoppyColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.inventory_2_rounded,
                color: PoppyColors.ink,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Item history',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: PoppyColors.ink),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (archived.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PoppyMascotFrame(
                    assetPath: 'assets/cat-empty.png',
                    size: 130,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No archived items yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: archived.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = archived[index];
                  final loggedAt = item.archivedAt ?? item.createdAt;
                  return Container(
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
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: item.category.chipColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            item.category.icon,
                            size: 20,
                            color: PoppyColors.ink,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.category.label} · ${formatDateTime(loggedAt)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formatPeso(item.price),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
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
                ? PoppyColors.white.withValues(alpha: 0.78)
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
