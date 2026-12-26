import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../services/home_widget_service.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';
import 'app_lock_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.store,
    this.onLockApp,
  });

  final PoppyStore store;
  final VoidCallback? onLockApp;

  List<BuyItem> get _sectionUncheckedItems {
    final unchecked = store.items.where((e) => !e.isChecked).toList();
    return unchecked.where((e) {
      if (store.checklistWidgetSection == ChecklistWidgetSection.onlineShopping) {
        return e.category == ItemCategory.onlineShopping;
      }
      return e.category != ItemCategory.onlineShopping;
    }).toList();
  }

  List<BuyItem> get _previewChecklistItems {
    final sectionUnchecked = _sectionUncheckedItems;
    return [
      ...sectionUnchecked.where((e) => e.timing == BuyTiming.thisPayday),
      ...sectionUnchecked.where((e) => e.timing == BuyTiming.later),
    ].take(4).toList();
  }

  Future<void> _addWidgetToHomeScreen(
    BuildContext context, {
    required String style,
    required String widgetLabel,
  }) async {
    final unchecked = store.items.where((e) => !e.isChecked).toList();
    final checklistPayload = _previewChecklistItems
        .map((e) => {'name': e.name, 'price': formatPeso(e.price)})
        .toList();

    await HomeWidgetService.updateWidget(
      moneyLeft: formatPeso(store.moneyLeft),
      toBuyTotal: formatPeso(store.toBuyTotal),
      itemsLeft: unchecked.length,
      checklistTitle: store.checklistWidgetSection.widgetTitle,
      checklistCount: _sectionUncheckedItems.length,
      checklistJson: jsonEncode(checklistPayload),
    );
    final pinned = await HomeWidgetService.requestPinWidget(style: style);
    if (!context.mounted) return;

    if (pinned) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Follow the prompt to add $widgetLabel to your home screen!',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      await showPoppyPopup(
        context,
        assetPath: 'assets/cat-wave.png',
        title: 'Add $widgetLabel',
        message:
            'Long-press an empty space on your home screen, tap Widgets, and drag $widgetLabel onto your screen.',
        buttonLabel: 'Got it!',
        buttonColor: PoppyColors.yellow,
      );
    }
  }

  Future<void> _changeAppLock(BuildContext context) async {
    final verified = await showVerifyAppLockDialog(
      context,
      store: store,
      actionLabel: 'change app lock',
    );
    if (!verified || !context.mounted) return;
    await showAppLockSetupDialog(context, store: store);
  }

  Future<void> _turnOffAppLock(BuildContext context) async {
    final verified = await showVerifyAppLockDialog(
      context,
      store: store,
      actionLabel: 'turn off app lock',
    );
    if (!verified || !context.mounted) return;
    final confirmed = await showPoppyConfirmDialog(
      context,
      title: 'Turn off app lock?',
      message:
          'Anyone using this device will be able to open Pawket without a passcode.',
      confirmLabel: 'Turn off',
    );
    if (!confirmed) return;
    await store.disableAppLock();
  }

  @override
  Widget build(BuildContext context) {
    final remainingCount = store.items.where((e) => !e.isChecked).length;
    final itemsLabel =
        remainingCount == 1 ? '1 item left' : '$remainingCount items left';
    final sectionCount = _sectionUncheckedItems.length;
    final checklistPreview = _previewChecklistItems;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                        'Profile',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      Text(
                        'Settings & home widgets',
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
            const SizedBox(height: 14),
            PoppyCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: PoppyColors.skyTop,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.widgets_rounded,
                          size: 19,
                          color: PoppyColors.ink,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Home screen widgets',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              'Choose a summary card or To Buy checklist',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Summary widget',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _WidgetPreviewFrame(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Money left',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              Text(
                                formatPeso(store.moneyLeft),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: store.moneyLeft < 0
                                          ? PoppyColors.red
                                          : PoppyColors.ink,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'To buy: ${formatPeso(store.toBuyTotal)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: PoppyColors.red,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              _YellowPill(label: itemsLabel),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const PoppyMascotFrame(
                          assetPath: 'assets/cat-wave.png',
                          size: 90,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  PoppyButton(
                    label: 'Add summary widget',
                    icon: Icons.add_to_home_screen_rounded,
                    color: PoppyColors.yellow,
                    onPressed: () => _addWidgetToHomeScreen(
                      context,
                      style: 'summary',
                      widgetLabel: 'Pawket Summary',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'To Buy checklist widget',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: PoppyColors.inputBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: ChecklistWidgetSection.values.map((section) {
                        final selected = store.checklistWidgetSection == section;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => store.setChecklistWidgetSection(section),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected
                                    ? PoppyColors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: PoppyColors.ink
                                              .withValues(alpha: 0.08),
                                          offset: const Offset(0, 2),
                                          blurRadius: 6,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Text(
                                section.label,
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: PoppyColors.ink,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _WidgetPreviewFrame(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const PoppyMascotFrame(
                              assetPath: 'assets/cat-wave.png',
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                store.checklistWidgetSection.widgetTitle,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            _YellowPill(label: '$sectionCount left'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (checklistPreview.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'Nothing to buy yet!',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          )
                        else
                          for (final item in checklistPreview)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  const Text(
                                    '♡',
                                    style: TextStyle(
                                      color: PoppyColors.red,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: PoppyColors.ink,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    formatPeso(item.price),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  PoppyButton(
                    label: 'Add checklist widget',
                    icon: Icons.checklist_rounded,
                    color: PoppyColors.skyTop,
                    onPressed: () => _addWidgetToHomeScreen(
                      context,
                      style: 'checklist',
                      widgetLabel: 'Pawket To Buy',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PoppyCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: PoppyColors.softYellow,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 19,
                          color: PoppyColors.ink,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'App lock',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              store.isAppLockEnabled
                                  ? 'Enabled · ${store.appLockType.label}'
                                  : 'Off · Protect Pawket with PIN or password',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (!store.isAppLockEnabled)
                    PoppyButton(
                      label: 'Set up app lock',
                      icon: Icons.lock_outline_rounded,
                      color: PoppyColors.yellow,
                      onPressed: () => showAppLockSetupDialog(
                        context,
                        store: store,
                      ),
                    )
                  else ...[
                    if (onLockApp != null) ...[
                      PoppyButton(
                        label: 'Lock app now',
                        icon: Icons.lock_rounded,
                        color: PoppyColors.yellow,
                        height: 46,
                        onPressed: onLockApp,
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: PoppyButton(
                            label: 'Change lock',
                            color: PoppyColors.skyTop,
                            height: 46,
                            onPressed: () => _changeAppLock(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PoppyButton(
                            label: 'Turn off',
                            color: PoppyColors.softPink,
                            textColor: PoppyColors.red,
                            height: 46,
                            onPressed: () => _turnOffAppLock(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            PoppyCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 24,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: PoppyColors.skyTop,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.pets_rounded,
                      color: PoppyColors.ink,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pawket',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Offline-first · All data stays on your device',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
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

class _WidgetPreviewFrame extends StatelessWidget {
  const _WidgetPreviewFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PoppyColors.white,
            Color(0xFFDFF1FF),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFB8E0FF),
          width: 1.5,
        ),
      ),
      child: child,
    );
  }
}

class _YellowPill extends StatelessWidget {
  const _YellowPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: PoppyColors.softYellow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: PoppyColors.ink,
        ),
      ),
    );
  }
}
