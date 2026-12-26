import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({
    super.key,
    required this.store,
    required this.onUnlocked,
  });

  final PoppyStore store;
  final VoidCallback onUnlocked;

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final _textController = TextEditingController();
  String _pin = '';
  bool _obscureText = true;
  String? _errorText;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onDigitTap(String digit) {
    final targetLen = widget.store.appLockPinLength;
    if (_pin.length >= targetLen) return;
    setState(() {
      _pin += digit;
      _errorText = null;
    });
    if (_pin.length == targetLen) {
      _submitPin();
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorText = null;
    });
  }

  void _submitPin() {
    if (widget.store.verifyAppLock(_pin)) {
      widget.onUnlocked();
    } else {
      setState(() {
        _pin = '';
        _errorText = 'Wrong PIN, try again!';
      });
    }
  }

  void _submitText() {
    final attempt = _textController.text;
    if (widget.store.verifyAppLock(attempt)) {
      widget.onUnlocked();
    } else {
      setState(() => _errorText = 'Wrong password, try again!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPin = widget.store.appLockType == AppLockType.pin;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/app-lock.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            cacheWidth: 1080,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 30,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Leave the upper ~55% open so the office cat stays visible.
                        SizedBox(height: constraints.maxHeight * 0.48),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 340),
                            child: _CatShapedContainer(
                              child: isPin
                                  ? _buildPinPad(context)
                                  : _buildTextUnlock(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinPad(BuildContext context) {
    final pinLength = widget.store.appLockPinLength;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _errorText ?? 'Enter PIN',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: _errorText != null ? PoppyColors.red : PoppyColors.ink,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(pinLength, (index) {
            final filled = index < _pin.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              margin: const EdgeInsets.symmetric(horizontal: 6),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: filled ? PoppyColors.navBlue : PoppyColors.inputBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: filled ? PoppyColors.navBlue : PoppyColors.mutedInk,
                  width: 1.5,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ]) ...[
          Row(
            children: [
              for (var i = 0; i < row.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _CatNumpadKey(
                    label: row[i],
                    onTap: () => _onDigitTap(row[i]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: _CatNumpadKey(
                icon: Icons.backspace_outlined,
                color: PoppyColors.softPink,
                iconColor: PoppyColors.red,
                onTap: _onBackspace,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _CatNumpadKey(
                label: '0',
                onTap: () => _onDigitTap('0'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _CatNumpadKey(
                icon: Icons.check_rounded,
                color: PoppyColors.yellow,
                iconColor: PoppyColors.ink,
                onTap: _submitPin,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextUnlock(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _errorText ?? 'Enter password',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: _errorText != null ? PoppyColors.red : PoppyColors.ink,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _textController,
          obscureText: _obscureText,
          onSubmitted: (_) => _submitText(),
          onChanged: (_) {
            if (_errorText != null) setState(() => _errorText = null);
          },
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Password',
            hintStyle: TextStyle(
              fontFamily: 'Fredoka',
              color: PoppyColors.mutedInk.withValues(alpha: 0.65),
            ),
            filled: true,
            fillColor: PoppyColors.inputBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscureText = !_obscureText),
              icon: Icon(
                _obscureText
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                color: PoppyColors.mutedInk,
                size: 20,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: PoppyColors.navBlue,
                width: 1.6,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        PoppyButton(
          label: 'Unlock',
          icon: Icons.lock_open_rounded,
          color: PoppyColors.yellow,
          height: 46,
          onPressed: _submitText,
        ),
      ],
    );
  }
}

class _CatNumpadKey extends StatelessWidget {
  const _CatNumpadKey({
    this.label,
    this.icon,
    this.color = PoppyColors.inputBg,
    this.iconColor = PoppyColors.ink,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 44,
          child: Center(
            child: label != null
                ? Text(
                    label!,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: PoppyColors.ink,
                    ),
                  )
                : Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}

/// Cat-head shaped card with pointy ears, pink inner ears, and subtle whiskers.
class _CatShapedContainer extends StatelessWidget {
  const _CatShapedContainer({required this.child});

  final Widget child;
  static const double _earHeight = 26;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _CatContainerPainter(earHeight: _earHeight),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, _earHeight + 16, 20, 18),
        child: child,
      ),
    );
  }
}

class _CatContainerPainter extends CustomPainter {
  const _CatContainerPainter({required this.earHeight});

  final double earHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final bodyTop = earHeight;
    final bodyRect = Rect.fromLTWH(0, bodyTop, size.width, size.height - bodyTop);
    const radius = 28.0;

    final path = Path()
      ..moveTo(radius, bodyTop)
      // Left ear
      ..lineTo(size.width * 0.14, bodyTop)
      ..lineTo(size.width * 0.21, 2)
      ..quadraticBezierTo(size.width * 0.23, -2, size.width * 0.26, 2)
      ..lineTo(size.width * 0.36, bodyTop)
      // Top forehead
      ..lineTo(size.width * 0.64, bodyTop)
      // Right ear
      ..lineTo(size.width * 0.74, 2)
      ..quadraticBezierTo(size.width * 0.77, -2, size.width * 0.79, 2)
      ..lineTo(size.width * 0.86, bodyTop)
      ..lineTo(size.width - radius, bodyTop)
      // Rounded body
      ..quadraticBezierTo(size.width, bodyTop, size.width, bodyTop + radius)
      ..lineTo(size.width, size.height - radius)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - radius,
        size.height,
      )
      ..lineTo(radius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - radius)
      ..lineTo(0, bodyTop + radius)
      ..quadraticBezierTo(0, bodyTop, radius, bodyTop)
      ..close();

    // Soft shadow
    canvas.drawShadow(path, PoppyColors.ink.withValues(alpha: 0.22), 10, false);

    // Warm cream-white fill
    final fillPaint = Paint()
      ..color = const Color(0xFFFFFDF8)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Soft border
    final borderPaint = Paint()
      ..color = const Color(0xFFEBD9B7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, borderPaint);

    // Inner pink ears
    final earPaint = Paint()
      ..color = PoppyColors.pink
      ..style = PaintingStyle.fill;
    final leftInnerEar = Path()
      ..moveTo(size.width * 0.18, bodyTop + 1)
      ..lineTo(size.width * 0.23, 8)
      ..lineTo(size.width * 0.31, bodyTop + 1)
      ..close();
    final rightInnerEar = Path()
      ..moveTo(size.width * 0.69, bodyTop + 1)
      ..lineTo(size.width * 0.77, 8)
      ..lineTo(size.width * 0.82, bodyTop + 1)
      ..close();
    canvas.drawPath(leftInnerEar, earPaint);
    canvas.drawPath(rightInnerEar, earPaint);

    // Subtle whiskers on left & right
    final whiskerPaint = Paint()
      ..color = const Color(0xFFD8C39E)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final whiskerY = bodyRect.top + 28;
    canvas.drawLine(
      Offset(6, whiskerY),
      Offset(-10, whiskerY - 4),
      whiskerPaint,
    );
    canvas.drawLine(
      Offset(6, whiskerY + 8),
      Offset(-12, whiskerY + 10),
      whiskerPaint,
    );
    canvas.drawLine(
      Offset(size.width - 6, whiskerY),
      Offset(size.width + 10, whiskerY - 4),
      whiskerPaint,
    );
    canvas.drawLine(
      Offset(size.width - 6, whiskerY + 8),
      Offset(size.width + 12, whiskerY + 10),
      whiskerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CatContainerPainter oldDelegate) =>
      oldDelegate.earHeight != earHeight;
}

/// Dialog for setting up or changing the App Lock (Numerical PIN or Text password).
Future<void> showAppLockSetupDialog(
  BuildContext context, {
  required PoppyStore store,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _AppLockSetupDialog(store: store),
  );
}

/// Prompts the user to verify their current PIN or password before sensitive
/// app-lock changes (e.g. changing or turning off the lock).
Future<bool> showVerifyAppLockDialog(
  BuildContext context, {
  required PoppyStore store,
  required String actionLabel,
}) async {
  if (!store.isAppLockEnabled) return true;
  final verified = await showDialog<bool>(
    context: context,
    builder: (_) => _VerifyAppLockDialog(
      store: store,
      actionLabel: actionLabel,
    ),
  );
  return verified ?? false;
}

class _VerifyAppLockDialog extends StatefulWidget {
  const _VerifyAppLockDialog({
    required this.store,
    required this.actionLabel,
  });

  final PoppyStore store;
  final String actionLabel;

  @override
  State<_VerifyAppLockDialog> createState() => _VerifyAppLockDialogState();
}

class _VerifyAppLockDialogState extends State<_VerifyAppLockDialog> {
  final _controller = TextEditingController();
  bool _obscure = true;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify() {
    final isPin = widget.store.appLockType == AppLockType.pin;
    if (widget.store.verifyAppLock(_controller.text)) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _errorText = 'Incorrect ${isPin ? 'PIN' : 'password'}. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPin = widget.store.appLockType == AppLockType.pin;

    return Dialog(
      backgroundColor: PoppyColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: PoppyColors.softYellow,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      color: PoppyColors.ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verify passcode',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(
                          'Enter your ${isPin ? 'PIN' : 'password'} to ${widget.actionLabel}.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _controller,
                obscureText: _obscure,
                autofocus: true,
                keyboardType:
                    isPin ? TextInputType.number : TextInputType.text,
                inputFormatters: isPin
                    ? [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ]
                    : null,
                onSubmitted: (_) => _verify(),
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                decoration: InputDecoration(
                  hintText: isPin ? 'Current PIN' : 'Current password',
                  filled: true,
                  fillColor: PoppyColors.inputBg,
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: PoppyColors.mutedInk,
                      size: 20,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: PoppyColors.red),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PoppyButton(
                      label: 'Cancel',
                      color: PoppyColors.inputBg,
                      textColor: PoppyColors.ink,
                      height: 46,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PoppyButton(
                      label: 'Verify',
                      color: PoppyColors.yellow,
                      height: 46,
                      onPressed: _verify,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppLockSetupDialog extends StatefulWidget {
  const _AppLockSetupDialog({required this.store});

  final PoppyStore store;

  @override
  State<_AppLockSetupDialog> createState() => _AppLockSetupDialogState();
}

class _AppLockSetupDialogState extends State<_AppLockSetupDialog> {
  late AppLockType _type;
  final _passController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _type = widget.store.appLockType;
  }

  @override
  void dispose() {
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final secret = _passController.text;
    final confirm = _confirmController.text;

    if (_type == AppLockType.pin) {
      if (secret.length < 4 || secret.length > 8 || int.tryParse(secret) == null) {
        setState(() => _errorText = 'Enter a 4 to 8 digit PIN.');
        return;
      }
    } else {
      if (secret.trim().length < 3) {
        setState(() => _errorText = 'Password must be at least 3 characters.');
        return;
      }
    }

    if (secret != confirm) {
      setState(() => _errorText = 'Passcodes do not match.');
      return;
    }

    await widget.store.setAppLock(type: _type, secret: secret);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isPin = _type == AppLockType.pin;

    return Dialog(
      backgroundColor: PoppyColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: PoppyColors.softYellow,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      color: PoppyColors.ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.store.isAppLockEnabled
                          ? 'Change app lock'
                          : 'Set up app lock',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: AppLockType.values.map((t) {
                  final selected = _type == t;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: t == AppLockType.pin ? 8 : 0,
                      ),
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _type = t;
                          _passController.clear();
                          _confirmController.clear();
                          _errorText = null;
                        }),
                        child: Container(
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? PoppyColors.softYellow
                                : PoppyColors.inputBg,
                            borderRadius: BorderRadius.circular(14),
                            border: selected
                                ? Border.all(color: PoppyColors.ink, width: 1.5)
                                : null,
                          ),
                          child: Text(
                            t.label,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 13.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: PoppyColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passController,
                obscureText: true,
                keyboardType:
                    isPin ? TextInputType.number : TextInputType.text,
                inputFormatters: isPin
                    ? [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ]
                    : null,
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                decoration: InputDecoration(
                  hintText: isPin ? 'Enter 4-8 digit PIN' : 'Enter password',
                  filled: true,
                  fillColor: PoppyColors.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _confirmController,
                obscureText: true,
                keyboardType:
                    isPin ? TextInputType.number : TextInputType.text,
                inputFormatters: isPin
                    ? [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ]
                    : null,
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                decoration: InputDecoration(
                  hintText: isPin ? 'Confirm PIN' : 'Confirm password',
                  filled: true,
                  fillColor: PoppyColors.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: PoppyColors.red),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PoppyButton(
                      label: 'Cancel',
                      color: PoppyColors.inputBg,
                      textColor: PoppyColors.ink,
                      height: 46,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PoppyButton(
                      label: 'Save lock',
                      color: PoppyColors.yellow,
                      height: 46,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
