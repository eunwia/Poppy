import 'package:material_ui/material_ui.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.store,
    required this.onReady,
  });

  final PoppyStore store;
  final VoidCallback onReady;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.wait([
      widget.store.load(),
      Future<void>.delayed(const Duration(milliseconds: 1100)),
    ]);
    if (mounted) {
      widget.onReady();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PoppySkyBackground(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PoppyMascotFrame(
                  assetPath: 'assets/cat-wave.png',
                  size: 156,
                  isCircle: true,
                  padding: 14,
                  ringColor: PoppyColors.yellow,
                ),
                const SizedBox(height: 22),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                  decoration: BoxDecoration(
                    color: PoppyColors.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: PoppyColors.ink.withValues(alpha: 0.08),
                        offset: const Offset(0, 4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Text(
                    'Poppy',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: PoppyColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Payday list & money log',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: PoppyColors.ink.withValues(alpha: 0.78),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
