import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';
import 'add_item_screen.dart';
import 'item_history_screen.dart';

enum _BuySection {
  general('General'),
  onlineShopping('Online shopping');

  const _BuySection(this.label);
  final String label;
}

class ToBuyScreen extends StatefulWidget {
  const ToBuyScreen({super.key, required this.store});

  final PoppyStore store;

  @override
  State<ToBuyScreen> createState() => _ToBuyScreenState();
}

class _ToBuyScreenState extends State<ToBuyScreen> {
  _BuySection _section = _BuySection.general;

  Future<void> _openAddItem(BuildContext context, {BuyItem? item}) async {
    await showAddItemDialog(
      context,
      store: widget.store,
      existingItem: item,
      initialCategory: _section == _BuySection.onlineShopping
          ? ItemCategory.onlineShopping
          : null,
    );
  }

  Future<void> _openItemHistory(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ItemHistoryScreen(store: widget.store),
      ),
    );
  }

  Future<void> _handleToggle(BuildContext context, BuyItem item) async {
    final checkedNow = await widget.store.toggleItemChecked(item.id);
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

  Future<void> _handleArchive(BuildContext context, int boughtCount) async {
    final confirmed = await showPoppyConfirmDialog(
      context,
      title: 'Archive bought items?',
      message: boughtCount == 1
          ? 'Move 1 bought item to Item history?'
          : 'Move $boughtCount bought items to Item history?',
      confirmLabel: 'Archive',
      confirmColor: PoppyColors.yellow,
      confirmTextColor: PoppyColors.ink,
      iconBgColor: PoppyColors.softYellow,
      iconColor: PoppyColors.ink,
      icon: Icons.archive_rounded,
    );
    if (!confirmed || !context.mounted) return;
    final count = await widget.store.archiveBoughtItems();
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

  Future<bool> _confirmDeleteItem(BuildContext context, BuyItem item) {
    return showPoppyConfirmDialog(
      context,
      title: 'Delete item?',
      message: 'Remove "${item.name}" from your To Buy list?',
    );
  }

  bool _matchesSection(BuyItem item) {
    if (_section == _BuySection.onlineShopping) {
      return item.category == ItemCategory.onlineShopping;
    }
    return item.category != ItemCategory.onlineShopping;
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final allItems = store.items;
    final sectionItems = allItems.where(_matchesSection).toList();
    final uncheckedItems = sectionItems.where((e) => !e.isChecked).toList();
    final thisPaydayItems = uncheckedItems
        .where((e) => e.timing == BuyTiming.thisPayday)
        .toList();
    final laterItems =
        uncheckedItems.where((e) => e.timing == BuyTiming.later).toList();
    final boughtItems = sectionItems.where((e) => e.isChecked).toList();
    final remainingCount = allItems.where((e) => !e.isChecked).length;
    final generalUncheckedCount = allItems
        .where(
          (e) => !e.isChecked && e.category != ItemCategory.onlineShopping,
        )
        .length;
    final onlineUncheckedCount = allItems
        .where(
          (e) => !e.isChecked && e.category == ItemCategory.onlineShopping,
        )
        .length;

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
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Row(
              children: _BuySection.values.map((sec) {
                final selected = _section == sec;
                final count = sec == _BuySection.general
                    ? generalUncheckedCount
                    : onlineUncheckedCount;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: sec == _BuySection.general ? 8 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _section = sec),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? PoppyColors.white
                              : PoppyColors.frost,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: PoppyColors.ink.withValues(
                                      alpha: 0.08,
                                    ),
                                    offset: const Offset(0, 3),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          '${sec.label} ($count)',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 13.5,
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
          Expanded(
            child: sectionItems.isEmpty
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
                      if (thisPaydayItems.isNotEmpty) ...[
                        _TimingSectionHeader(
                          icon: Icons.bolt_rounded,
                          label: 'This payday (${thisPaydayItems.length})',
                        ),
                        const SizedBox(height: 8),
                        _buildReorderableTimingList(context, thisPaydayItems),
                      ],
                      if (thisPaydayItems.isNotEmpty && laterItems.isNotEmpty)
                        const _TimingDivider(),
                      if (laterItems.isNotEmpty) ...[
                        _TimingSectionHeader(
                          icon: Icons.schedule_rounded,
                          label: 'Later (${laterItems.length})',
                        ),
                        const SizedBox(height: 8),
                        _buildReorderableTimingList(context, laterItems),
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
                              onTap: () =>
                                  _handleArchive(context, boughtItems.length),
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
                          PoppySwipeToDelete(
                            itemKey: ValueKey('bought_${item.id}'),
                            onConfirmDelete: () =>
                                _confirmDeleteItem(context, item),
                            onDelete: () => widget.store.deleteItem(item.id),
                            child: _FinchBuyItemRow(
                              item: item,
                              onToggle: () => _handleToggle(context, item),
                              onTap: () => _openAddItem(context, item: item),
                            ),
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

  Widget _buildReorderableTimingList(
    BuildContext context,
    List<BuyItem> items,
  ) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      proxyDecorator: (child, index, animation) {
        return Material(
          color: Colors.transparent,
          elevation: 0,
          child: child,
        );
      },
      itemCount: items.length,
      onReorderItem: (oldIndex, newIndex) =>
          widget.store.reorderItems(items, oldIndex, newIndex),
      itemBuilder: (context, index) {
        final item = items[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey('reorder_${item.id}'),
          index: index,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PoppySwipeToDelete(
              itemKey: ValueKey('buy_${item.id}'),
              onConfirmDelete: () => _confirmDeleteItem(context, item),
              onDelete: () => widget.store.deleteItem(item.id),
              child: _FinchBuyItemRow(
                item: item,
                dragIndex: index,
                onToggle: () => _handleToggle(context, item),
                onTap: () => _openAddItem(context, item: item),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TimingSectionHeader extends StatelessWidget {
  const _TimingSectionHeader({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: PoppyColors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: PoppyColors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _TimingDivider extends StatelessWidget {
  const _TimingDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1.5,
              decoration: BoxDecoration(
                color: PoppyColors.white.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Icon(
              Icons.pets_rounded,
              size: 13,
              color: PoppyColors.white.withValues(alpha: 0.75),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.5,
              decoration: BoxDecoration(
                color: PoppyColors.white.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(999),
              ),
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
    this.dragIndex,
  });

  final BuyItem item;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final int? dragIndex;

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
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: item.category.chipColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: item.category == ItemCategory.onlineShopping &&
                        item.platform != null
                    ? Padding(
                        padding: const EdgeInsets.all(3),
                        child: Image.asset(
                          item.platform!.assetPath,
                          fit: BoxFit.contain,
                          cacheWidth: 128,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(3),
                        child: Image.asset(
                          item.category.assetPath,
                          fit: BoxFit.contain,
                          cacheWidth: 128,
                        ),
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
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            borderRadius: 18,
            onTap: onTap,
            child: Row(
              children: [
                if (dragIndex != null) ...[
                  ReorderableDragStartListener(
                    index: dragIndex!,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        size: 18,
                        color: PoppyColors.mutedInk.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ],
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
                        item.category == ItemCategory.onlineShopping &&
                                item.platform != null
                            ? '${item.category.label} · ${item.platform!.label} · ${item.timing.label}'
                            : '${item.category.label} · ${item.timing.label}',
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
