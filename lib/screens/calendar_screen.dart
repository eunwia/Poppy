import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store});

  final PoppyStore store;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
      _selectedDate = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final year = _visibleMonth.year;
    final month = _visibleMonth.month;
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    // Sun = 0, Mon = 1, ..., Sat = 6
    final leadingBlanks = firstDay.weekday % 7;
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    final selectedMood = widget.store.moodForDate(_selectedDate);
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const shortWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const fullMonths = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PoppyFrostPill(
                  padding: const EdgeInsets.all(8),
                  borderRadius: 999,
                  onTap: () => _changeMonth(-1),
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    color: PoppyColors.ink,
                    size: 22,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      fullMonths[month - 1],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: PoppyColors.ink.withValues(alpha: 0.78),
                          ),
                    ),
                    Text(
                      '${_selectedDate.day}, $year',
                      style:
                          Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontSize: 26,
                              ),
                    ),
                  ],
                ),
                PoppyFrostPill(
                  padding: const EdgeInsets.all(8),
                  borderRadius: 999,
                  onTap: () => _changeMonth(1),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: PoppyColors.ink,
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: weekdays
                  .map(
                    (w) => Expanded(
                      child: Center(
                        child: Text(
                          w,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: PoppyColors.ink.withValues(alpha: 0.72),
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 10),
            for (var r = 0; r < rowCount; r++) ...[
              Row(
                children: List.generate(7, (c) {
                  final cellIndex = r * 7 + c;
                  final dayNum = cellIndex - leadingBlanks + 1;
                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 62));
                  }

                  final date = DateTime(year, month, dayNum);
                  final mood = widget.store.moodForDate(date);
                  final isSelected = date.year == _selectedDate.year &&
                      date.month == _selectedDate.month &&
                      date.day == _selectedDate.day;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedDate = date),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          mood != null
                              ? CatMoodIcon(mood: mood, size: 38)
                              : Container(
                                  width: 34,
                                  height: 34,
                                  margin: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: PoppyColors.white.withValues(
                                      alpha: 0.55,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? PoppyColors.yellow
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$dayNum',
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: PoppyColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            PoppyCard(
              color: PoppyColors.white,
              padding: const EdgeInsets.all(16),
              borderRadius: 24,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    SizedBox(
                      width: 78,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          selectedMood != null
                              ? CatMoodIcon(mood: selectedMood, size: 54)
                              : Container(
                                  width: 50,
                                  height: 50,
                                  decoration: const BoxDecoration(
                                    color: PoppyColors.inputBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.pets_rounded,
                                    color: PoppyColors.mutedInk,
                                    size: 24,
                                  ),
                                ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: PoppyColors.inputBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${_selectedDate.day} ${shortWeekdays[_selectedDate.weekday - 1]}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: PoppyColors.ink,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    VerticalDivider(
                      width: 22,
                      thickness: 1.2,
                      color: PoppyColors.ink.withValues(alpha: 0.10),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedMood?.label ?? 'Pick day mood',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: DayMood.values.map((mood) {
                              final active = selectedMood == mood;
                              return GestureDetector(
                                onTap: () => widget.store.setDayMood(
                                  _selectedDate,
                                  active ? null : mood,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? mood.color
                                        : PoppyColors.inputBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: active
                                        ? Border.all(
                                            color: PoppyColors.ink,
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CatMoodIcon(mood: mood, size: 22),
                                      const SizedBox(width: 6),
                                      Text(
                                        mood.label,
                                        style: TextStyle(
                                          fontFamily: 'Fredoka',
                                          fontSize: 13,
                                          fontWeight: active
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: PoppyColors.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cute custom-painted cat head icon for calendar day moods.
class CatMoodIcon extends StatelessWidget {
  const CatMoodIcon({
    super.key,
    required this.mood,
    this.size = 38,
  });

  final DayMood mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CatMoodPainter(mood: mood),
      ),
    );
  }
}

class _CatMoodPainter extends CustomPainter {
  const _CatMoodPainter({required this.mood});

  final DayMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..color = mood.color
      ..style = PaintingStyle.fill;

    // Cat head + pointy ears path.
    final path = Path()
      // Left ear
      ..moveTo(w * 0.16, h * 0.42)
      ..lineTo(w * 0.18, h * 0.12)
      ..quadraticBezierTo(w * 0.22, h * 0.08, w * 0.40, h * 0.24)
      // Top of head
      ..quadraticBezierTo(w * 0.50, h * 0.21, w * 0.60, h * 0.24)
      // Right ear
      ..quadraticBezierTo(w * 0.78, h * 0.08, w * 0.82, h * 0.12)
      ..lineTo(w * 0.84, h * 0.42)
      // Rounded cheeks & chin
      ..cubicTo(w * 0.94, h * 0.58, w * 0.86, h * 0.90, w * 0.50, h * 0.90)
      ..cubicTo(w * 0.14, h * 0.90, w * 0.06, h * 0.58, w * 0.16, h * 0.42)
      ..close();

    canvas.drawPath(path, fillPaint);

    // Subtle inner ears
    final innerEarPaint = Paint()
      ..color = PoppyColors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;
    final leftEar = Path()
      ..moveTo(w * 0.21, h * 0.34)
      ..lineTo(w * 0.22, h * 0.18)
      ..lineTo(w * 0.34, h * 0.27)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.79, h * 0.34)
      ..lineTo(w * 0.78, h * 0.18)
      ..lineTo(w * 0.66, h * 0.27)
      ..close();
    canvas.drawPath(leftEar, innerEarPaint);
    canvas.drawPath(rightEar, innerEarPaint);

    final faceStroke = Paint()
      ..color = PoppyColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.065).clamp(1.2, 3.0)
      ..strokeCap = StrokeCap.round;

    final eyeFill = Paint()
      ..color = PoppyColors.ink
      ..style = PaintingStyle.fill;

    // Eyes + mouth per mood.
    switch (mood) {
      case DayMood.workDay:
        // Crisp dot eyes + small calm smile.
        canvas.drawCircle(
          Offset(w * 0.36, h * 0.52),
          w * 0.055,
          eyeFill,
        );
        canvas.drawCircle(
          Offset(w * 0.64, h * 0.52),
          w * 0.055,
          eyeFill,
        );
        final mouth = Path()
          ..moveTo(w * 0.42, h * 0.64)
          ..quadraticBezierTo(w * 0.50, h * 0.71, w * 0.58, h * 0.64);
        canvas.drawPath(mouth, faceStroke);

      case DayMood.holiday:
        // Happy arched eyes (^ ^) + open grin!
        final leftEye = Path()
          ..moveTo(w * 0.29, h * 0.53)
          ..quadraticBezierTo(w * 0.36, h * 0.44, w * 0.43, h * 0.53);
        final rightEye = Path()
          ..moveTo(w * 0.57, h * 0.53)
          ..quadraticBezierTo(w * 0.64, h * 0.44, w * 0.71, h * 0.53);
        canvas.drawPath(leftEye, faceStroke);
        canvas.drawPath(rightEye, faceStroke);
        final grin = Path()
          ..moveTo(w * 0.38, h * 0.62)
          ..quadraticBezierTo(w * 0.50, h * 0.78, w * 0.62, h * 0.62)
          ..close();
        canvas.drawPath(grin, eyeFill);

      case DayMood.restDay:
        // Cozy closed eyes (- -) + tiny 'w' mouth.
        canvas.drawLine(
          Offset(w * 0.30, h * 0.52),
          Offset(w * 0.41, h * 0.52),
          faceStroke,
        );
        canvas.drawLine(
          Offset(w * 0.59, h * 0.52),
          Offset(w * 0.70, h * 0.52),
          faceStroke,
        );
        final mouth = Path()
          ..moveTo(w * 0.43, h * 0.64)
          ..quadraticBezierTo(w * 0.50, h * 0.70, w * 0.57, h * 0.64);
        canvas.drawPath(mouth, faceStroke);

      case DayMood.payDay:
        // Big bright eyes + cheerful 'w' cat smile!
        canvas.drawCircle(
          Offset(w * 0.36, h * 0.51),
          w * 0.065,
          eyeFill,
        );
        canvas.drawCircle(
          Offset(w * 0.64, h * 0.51),
          w * 0.065,
          eyeFill,
        );
        final catSmile = Path()
          ..moveTo(w * 0.39, h * 0.64)
          ..quadraticBezierTo(w * 0.445, h * 0.71, w * 0.50, h * 0.64)
          ..quadraticBezierTo(w * 0.555, h * 0.71, w * 0.61, h * 0.64);
        canvas.drawPath(catSmile, faceStroke);

      case DayMood.absent:
        // Little X / droopy eyes + small flat/sad mouth.
        canvas.drawCircle(
          Offset(w * 0.36, h * 0.53),
          w * 0.052,
          eyeFill,
        );
        canvas.drawCircle(
          Offset(w * 0.64, h * 0.53),
          w * 0.052,
          eyeFill,
        );
        final sadMouth = Path()
          ..moveTo(w * 0.42, h * 0.69)
          ..quadraticBezierTo(w * 0.50, h * 0.62, w * 0.58, h * 0.69);
        canvas.drawPath(sadMouth, faceStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _CatMoodPainter oldDelegate) =>
      oldDelegate.mood != mood;
}
