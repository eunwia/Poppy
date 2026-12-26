import 'package:material_ui/material_ui.dart';
import 'screens/app_lock_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/history_screen.dart';
import 'screens/money_screen.dart';
import 'screens/profile_screen.dart';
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

class _PoppyAppState extends State<PoppyApp> with WidgetsBindingObserver {
  late bool _showSplash;
  late bool _unlocked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _showSplash = !widget.skipSplash;
    _unlocked = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && widget.store.isAppLockEnabled) {
      setState(() => _unlocked = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pawket',
      debugShowCheckedModeBanner: false,
      theme: PoppyTheme.themeData,
      home: _showSplash
          ? SplashScreen(
              store: widget.store,
              onReady: () => setState(() => _showSplash = false),
            )
          : (widget.store.isAppLockEnabled && !_unlocked)
              ? AppLockScreen(
                  store: widget.store,
                  onUnlocked: () => setState(() => _unlocked = true),
                )
              : PoppyHomeShell(
                  store: widget.store,
                  onLockApp: () => setState(() => _unlocked = false),
                ),
    );
  }
}

class PoppyHomeShell extends StatefulWidget {
  const PoppyHomeShell({
    super.key,
    required this.store,
    this.onLockApp,
  });

  final PoppyStore store;
  final VoidCallback? onLockApp;

  @override
  State<PoppyHomeShell> createState() => _PoppyHomeShellState();
}

class _PoppyHomeShellState extends State<PoppyHomeShell> {
  int _tabIndex = 0;
  final Set<int> _visitedTabs = {0};

  Widget _buildTab(int index) {
    if (!_visitedTabs.contains(index)) {
      return const SizedBox.shrink();
    }
    Widget content;
    switch (index) {
      case 0:
        content = ToBuyScreen(store: widget.store);
      case 1:
        content = MoneyScreen(store: widget.store);
      case 2:
        content = CalendarScreen(store: widget.store);
      case 3:
        content = HistoryScreen(store: widget.store);
      case 4:
        content = ProfileScreen(
          store: widget.store,
          onLockApp: widget.onLockApp,
        );
      default:
        content = const SizedBox.shrink();
    }
    return RepaintBoundary(child: content);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PoppySkyBackground(
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) {
            return IndexedStack(
              index: _tabIndex,
              children: List.generate(5, _buildTab),
            );
          },
        ),
      ),
      bottomNavigationBar: _FinchBottomBar(
        currentIndex: _tabIndex,
        onTap: (index) => setState(() {
          _tabIndex = index;
          _visitedTabs.add(index);
        }),
      ),
    );
  }
}

class _FinchBottomBar extends StatelessWidget {
  const _FinchBottomBar({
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
      (label: 'Calendar', icon: Icons.calendar_month_rounded),
      (label: 'History', icon: Icons.receipt_long_rounded),
      (label: 'Profile', icon: Icons.person_rounded),
    ];

    return ColoredBox(
      color: PoppyColors.navBlue,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = currentIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? PoppyColors.white.withValues(alpha: 0.25)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          item.icon,
                          size: 24,
                          color: selected
                              ? PoppyColors.yellow
                              : PoppyColors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12.5,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: PoppyColors.white,
                        ),
                      ),
                    ],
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
