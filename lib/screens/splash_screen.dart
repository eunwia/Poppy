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
    await Future.wait([
      widget.store.load(),
      precacheImage(
        const ResizeImage(AssetImage('assets/cat-wave.png'), width: 256),
        context,
      ),
      precacheImage(
        const ResizeImage(AssetImage('assets/cat-empty.png'), width: 512),
        context,
      ),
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
