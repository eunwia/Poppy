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
  static const _logoProvider = ResizeImage(
    AssetImage('assets/pawket-logo.png'),
    width: 512,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _init();
    }
  }

  Future<void> _init() async {
    await precacheImage(_logoProvider, context);
    if (!mounted) return;
    const precachePaths = [
      ('assets/cat-wave.png', 256),
      ('assets/cat-money.png', 256),
      ('assets/cat-notes.png', 256),
      ('assets/cat-empty.png', 512),
      ('assets/cat-sleeping.png', 512),
      ('assets/calendar-icons/workday.png', 144),
      ('assets/calendar-icons/holiday.png', 144),
      ('assets/calendar-icons/restday.png', 144),
      ('assets/calendar-icons/payday.png', 144),
      ('assets/calendar-icons/absent.png', 144),
    ];
    await Future.wait([
      widget.store.load(),
      for (final (path, width) in precachePaths)
        precacheImage(ResizeImage(AssetImage(path), width: width), context),
      Future<void>.delayed(const Duration(milliseconds: 1400)),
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
                const SizedBox(
                  width: 210,
                  height: 210,
                  child: Image(
                    image: _logoProvider,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 22),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3.2,
                    color: PoppyColors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Loading...',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: PoppyColors.white,
                        fontWeight: FontWeight.w600,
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
