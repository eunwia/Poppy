import 'package:material_ui/material_ui.dart';
import '../theme/poppy_theme.dart';

/// Soft pastel sky-blue gradient background inspired by cozy quest apps.
class PoppySkyBackground extends StatelessWidget {
  const PoppySkyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            PoppyColors.skyTop,
            PoppyColors.skyMid,
            PoppyColors.skyBottom,
          ],
        ),
      ),
      child: child,
    );
  }
}

/// Crisp white rounded card with soft elevation.
class PoppyCard extends StatelessWidget {
  const PoppyCard({
    super.key,
    required this.child,
    this.color = PoppyColors.white,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.hasShadow = true,
    this.onTap,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool hasShadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: hasShadow
            ? [
                BoxShadow(
                  color: PoppyColors.ink.withValues(alpha: 0.08),
                  offset: const Offset(0, 4),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: onTap != null ? Clip.antiAlias : Clip.none,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Soft frosted pill container for header stats and badges.
class PoppyFrostPill extends StatelessWidget {
  const PoppyFrostPill({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.borderRadius = 20,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PoppyColors.frost,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Rounded pill button.
class PoppyButton extends StatelessWidget {
  const PoppyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = PoppyColors.yellow,
    this.textColor = PoppyColors.ink,
    this.icon,
    this.height = 52,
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
        color: onPressed == null ? Colors.grey.shade300 : color,
        borderRadius: BorderRadius.circular(999),
        boxShadow: onPressed == null
            ? null
            : [
                BoxShadow(
                  color: PoppyColors.ink.withValues(alpha: 0.10),
                  offset: const Offset(0, 4),
                  blurRadius: 10,
                ),
              ],
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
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

/// Displays a mascot PNG cleanly without stretching, cropping, or a surrounding frame.
class PoppyMascotFrame extends StatelessWidget {
  const PoppyMascotFrame({
    super.key,
    required this.assetPath,
    this.size = 110,
    this.isCircle = true,
    this.padding = 0,
    this.ringColor,
  });

  final String assetPath;
  final double size;
  final bool isCircle;
  final double padding;
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        cacheWidth: (size * 3).round(),
      ),
    );
  }
}

/// Sunny yellow circular heart/check button on the right of To Buy cards.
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
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: checked ? PoppyColors.red : PoppyColors.yellow,
            shape: BoxShape.circle,
          ),
          child: Icon(
            checked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 19,
            color: PoppyColors.white,
          ),
        ),
      ),
    );
  }
}

/// Cute mascot popup used for checked-off items, payday logged, or wallet alerts.
Future<void> showPoppyPopup(
  BuildContext context, {
  required String assetPath,
  required String title,
  required String message,
  String buttonLabel = 'Yay!',
  Color buttonColor = PoppyColors.yellow,
  Color buttonTextColor = PoppyColors.ink,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      return Dialog(
        backgroundColor: PoppyColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PoppyMascotFrame(
                assetPath: assetPath,
                size: 150,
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
                textColor: buttonTextColor,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Confirmation dialog for destructive or risky actions.
Future<bool> showPoppyConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  String cancelLabel = 'Cancel',
  Color confirmColor = PoppyColors.red,
  Color confirmTextColor = PoppyColors.white,
  Color iconBgColor = PoppyColors.softPink,
  Color iconColor = PoppyColors.red,
  IconData icon = Icons.delete_outline_rounded,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return Dialog(
        backgroundColor: PoppyColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 30, color: iconColor),
                ),
                const SizedBox(height: 14),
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
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: PoppyButton(
                        label: cancelLabel,
                        color: PoppyColors.inputBg,
                        textColor: PoppyColors.ink,
                        height: 46,
                        onPressed: () => Navigator.of(ctx).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PoppyButton(
                        label: confirmLabel,
                        color: confirmColor,
                        textColor: confirmTextColor,
                        height: 46,
                        onPressed: () => Navigator.of(ctx).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return confirmed ?? false;
}

/// Wraps a list row so swiping left reveals a delete action and asks for confirmation.
class PoppySwipeToDelete extends StatelessWidget {
  const PoppySwipeToDelete({
    super.key,
    required this.itemKey,
    required this.onConfirmDelete,
    required this.onDelete,
    required this.child,
  });

  final Key itemKey;
  final Future<bool> Function() onConfirmDelete;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: itemKey,
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onConfirmDelete(),
      onDismissed: (_) => onDelete(),
      background: const SizedBox.shrink(),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: PoppyColors.red,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delete_outline_rounded,
              color: PoppyColors.white,
              size: 22,
            ),
            SizedBox(width: 6),
            Text(
              'Delete',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: PoppyColors.white,
              ),
            ),
          ],
        ),
      ),
      child: child,
    );
  }
}
