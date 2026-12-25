import 'package:material_ui/material_ui.dart';
import 'screens/history_screen.dart';
import 'screens/money_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/to_buy_screen.dart';
import 'state/poppy_store.dart';
import 'theme/poppy_theme.dart';
import 'widgets/poppy_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(PoppyApp(store: PoppyStore()));
}

class PoppyApp extends StatefulWidget {
  const PoppyApp({
    super.key,
    required this.store,
    this.skipSplash = false,
  });

  final PoppyStore store;
  final bool skipSplash;

  @override
  State<PoppyApp> createState() => _PoppyAppState();
}

class _PoppyAppState extends State<PoppyApp> {
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _showSplash = !widget.skipSplash;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Poppy',
      debugShowCheckedModeBanner: false,
      theme: PoppyTheme.themeData,
      home: _showSplash
          ? SplashScreen(
              store: widget.store,
              onReady: () => setState(() => _showSplash = false),
            )
          : PoppyHomeShell(store: widget.store),
    );
  }
}

class PoppyHomeShell extends StatefulWidget {
  const PoppyHomeShell({super.key, required this.store});

  final PoppyStore store;

  @override
  State<PoppyHomeShell> createState() => _PoppyHomeShellState();
}

class _PoppyHomeShellState extends State<PoppyHomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        return Scaffold(
          body: PolkaDotBackground(
            child: IndexedStack(
              index: _tabIndex,
              children: [
                ToBuyScreen(store: widget.store),
                MoneyScreen(store: widget.store),
                HistoryScreen(store: widget.store),
              ],
            ),
          ),
          bottomNavigationBar: _PoppyBottomBar(
            currentIndex: _tabIndex,
            onTap: (index) => setState(() => _tabIndex = index),
          ),
        );
      },
    );
  }
}

class _PoppyBottomBar extends StatelessWidget {
  const _PoppyBottomBar({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      (label: 'Buy', icon: Icons.favorite_rounded),
      (label: 'Money', icon: Icons.account_balance_wallet_rounded),
      (label: 'History', icon: Icons.receipt_long_rounded),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: PoppyColors.white,
        border: Border(
          top: BorderSide(color: PoppyColors.ink, width: 2.8),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = currentIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 52,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: selected ? PoppyColors.pink : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: selected
                          ? Border.all(color: PoppyColors.ink, width: 2.3)
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          size: 22,
                          color: selected
                              ? PoppyColors.ink
                              : PoppyColors.mutedInk,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 15,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? PoppyColors.ink
                                : PoppyColors.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
