import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../services/home_widget_service.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.store});

  final PoppyStore store;

  Future<void> _addWidgetToHomeScreen(BuildContext context) async {
    await HomeWidgetService.updateWidget(
      moneyLeft: formatPeso(store.moneyLeft),
      toBuyTotal: formatPeso(store.toBuyTotal),
      itemsLeft: store.items.where((e) => !e.isChecked).length,
    );
    final pinned = await HomeWidgetService.requestPinWidget();
    if (!context.mounted) return;

    if (pinned) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Follow the prompt to add Pawket to your home screen!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      await showPoppyPopup(
        context,
        assetPath: 'assets/cat-wave.png',
        title: 'Add Pawket widget',
        message:
            'Long-press an empty space on your home screen, tap Widgets, and drag Pawket onto your screen.',
        buttonLabel: 'Got it!',
        buttonColor: PoppyColors.yellow,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final remainingCount = store.items.where((e) => !e.isChecked).length;
    final itemsLabel =
        remainingCount == 1 ? '1 item left' : '$remainingCount items left';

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
                        'Settings & home widget',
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
                              'Home screen widget',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              'See your money left & items at a glance',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: PoppyColors.softYellow,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  itemsLabel,
                                  style: const TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: PoppyColors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const PoppyMascotFrame(
                          assetPath: 'assets/cat-wave.png',
                          size: 92,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PoppyButton(
                    label: 'Add widget to home screen',
                    icon: Icons.add_to_home_screen_rounded,
                    color: PoppyColors.yellow,
                    onPressed: () => _addWidgetToHomeScreen(context),
                  ),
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
