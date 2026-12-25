import 'package:material_ui/material_ui.dart';
import '../theme/poppy_theme.dart';

/// White background painted with small red polka dots.
class PolkaDotBackground extends StatelessWidget {
  const PolkaDotBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: PoppyColors.white),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _PolkaDotPainter(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _PolkaDotPainter extends CustomPainter {
  const _PolkaDotPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = PoppyColors.red.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    const spacing = 28.0;
    const radius = 3.2;

    var row = 0;
    for (var y = 10.0; y < size.height + spacing; y += spacing) {
      final offsetX = (row.isOdd) ? spacing / 2 : 0.0;
      for (var x = -spacing + offsetX; x < size.width + spacing; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cute hand-drawn card with thick near-black outline and solid offset shadow.
class PoppyCard extends StatelessWidget {
  const PoppyCard({
    super.key,
    required this.child,
    this.color = PoppyColors.white,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.borderWidth = 2.5,
    this.shadowOffset = 4,
    this.onTap,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: PoppyColors.ink, width: borderWidth),
        boxShadow: shadowOffset > 0
            ? [
                BoxShadow(
                  color: PoppyColors.ink,
                  offset: Offset(0, shadowOffset),
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - borderWidth),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(borderRadius - borderWidth),
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );
    return box;
  }
}

/// Big, rounded hand-drawn pill/button with thick outline.
class PoppyButton extends StatelessWidget {
  const PoppyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = PoppyColors.pink,
    this.textColor = PoppyColors.ink,
    this.icon,
    this.height = 54,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final double height;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: onPressed == null ? Colors.grey.shade200 : color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: PoppyColors.ink, width: 2.5),
        boxShadow: onPressed == null
            ? null
            : const [
                BoxShadow(
                  color: PoppyColors.ink,
                  offset: Offset(0, 3.5),
                  blurRadius: 0,
                ),
              ],
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: 22),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: content,
      ),
    );
  }
}

/// Shows a mascot PNG inside a white rounded card or circle so any white
/// background in the PNG blends naturally and never looks boxed on the dots,
/// and never stretches or crops the artwork.
class PoppyMascotFrame extends StatelessWidget {
  const PoppyMascotFrame({
    super.key,
    required this.assetPath,
    this.size = 96,
    this.isCircle = true,
    this.padding = 8,
    this.borderWidth = 2.5,
  });

  final String assetPath;
  final double size;
  final bool isCircle;
  final double padding;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: PoppyColors.white,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(24),
        border: Border.all(color: PoppyColors.ink, width: borderWidth),
        boxShadow: const [
          BoxShadow(
            color: PoppyColors.ink,
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// Round heart checkbox for the To Buy list (big 44x44+ tap target).
class HeartCheckbox extends StatelessWidget {
  const HeartCheckbox({
    super.key,
    required this.checked,
    required this.onTap,
  });

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: checked ? PoppyColors.red : PoppyColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: PoppyColors.ink, width: 2.5),
          ),
          child: Icon(
            checked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 21,
            color: checked ? PoppyColors.white : PoppyColors.red,
          ),
        ),
      ),
    );
  }
}

/// Cute mascot popup used for checked-off items, payday logged, or wallet warning.
Future<void> showPoppyPopup(
  BuildContext context, {
  required String assetPath,
  required String title,
  required String message,
  String buttonLabel = 'Yay!',
  Color buttonColor = PoppyColors.yellow,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      return Dialog(
        backgroundColor: PoppyColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: PoppyColors.ink, width: 3),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PoppyMascotFrame(
                assetPath: assetPath,
                size: 112,
                isCircle: true,
                padding: 10,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                      color: PoppyColors.mutedInk,
                    ),
              ),
              const SizedBox(height: 20),
              PoppyButton(
                label: buttonLabel,
                color: buttonColor,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
