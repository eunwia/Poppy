import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

class ItemHistoryScreen extends StatelessWidget {
  const ItemHistoryScreen({super.key, required this.store});

  final PoppyStore store;

  Future<bool> _confirmDelete(BuildContext context, BuyItem item) {
    return showPoppyConfirmDialog(
      context,
      title: 'Delete permanently?',
      message:
          'Permanently remove "${item.name}" from Item history? This cannot be undone.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PoppySkyBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: store,
            builder: (context, _) {
              final archived = store.archivedItems;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                    child: Row(
                      children: [
                        PoppyFrostPill(
                          padding: const EdgeInsets.all(8),
                          borderRadius: 999,
                          onTap: () => Navigator.of(context).pop(),
                          child: const Icon(
                            Icons.arrow_back_rounded,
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
                                'Item history',
                                style:
                                    Theme.of(context).textTheme.headlineLarge,
                              ),
                              Text(
                                'Archived bought items',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: PoppyColors.ink),
                              ),
                            ],
                          ),
                        ),
                        const PoppyMascotFrame(
                          assetPath: 'assets/cat-box.png',
                          size: 62,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: archived.isEmpty
                        ? Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 12,
                              ),
                              child: PoppyCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 22,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const PoppyMascotFrame(
                                      assetPath: 'assets/cat-empty.png',
                                      size: 160,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No archived items yet',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Bought items appear here after you tap "Archive list".',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                            itemCount: archived.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = archived[index];
                              final loggedAt =
                                  item.archivedAt ?? item.createdAt;
                              return PoppySwipeToDelete(
                                itemKey: ValueKey('archived_${item.id}'),
                                onConfirmDelete: () =>
                                    _confirmDelete(context, item),
                                onDelete: () =>
                                    store.deleteArchivedItem(item.id),
                                child: _ArchivedItemRow(
                                  item: item,
                                  loggedAt: loggedAt,
                                  onUndo: () async {
                                    await store.unarchiveItem(item.id);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Restored ${item.name} to To Buy',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  onDelete: () async {
                                    final confirmed =
                                        await _confirmDelete(context, item);
                                    if (!confirmed) return;
                                    await store.deleteArchivedItem(item.id);
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ArchivedItemRow extends StatelessWidget {
  const _ArchivedItemRow({
    required this.item,
    required this.loggedAt,
    required this.onUndo,
    required this.onDelete,
  });

  final BuyItem item;
  final DateTime loggedAt;
  final VoidCallback onUndo;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PoppyCard(
          padding: EdgeInsets.zero,
          borderRadius: 16,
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
                child: Padding(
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
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            borderRadius: 18,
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
                const SizedBox(width: 8),
                Text(
                  formatPeso(item.price),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: onUndo,
                  tooltip: 'Undo archive',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: PoppyColors.softYellow,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.undo_rounded,
                      size: 17,
                      color: PoppyColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: PoppyColors.softPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 17,
                      color: PoppyColors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
