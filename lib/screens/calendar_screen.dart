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
                  // Playful per-day tilt (-0.14 to +0.14 rad) so icons feel lively.
                  final tilt = ((dayNum * 7 % 5) - 2) * 0.07;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedDate = date),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          mood != null
                              ? CatMoodIcon(
                                  mood: mood,
                                  size: 50,
                                  tiltAngle: tilt,
                                )
                              : Container(
                                  width: 44,
                                  height: 44,
                                  margin: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: PoppyColors.white.withValues(
                                      alpha: 0.55,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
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
                                fontSize: 13,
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
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 10),
            PoppyCard(
              color: PoppyColors.white,
              padding: const EdgeInsets.all(18),
              borderRadius: 24,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          selectedMood != null
                              ? CatMoodIcon(
                                  mood: selectedMood,
                                  size: 68,
                                  tiltAngle: -0.07,
                                )
                              : Container(
                                  width: 58,
                                  height: 58,
                                  decoration: const BoxDecoration(
                                    color: PoppyColors.inputBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.pets_rounded,
                                    color: PoppyColors.mutedInk,
                                    size: 26,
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
                                      CatMoodIcon(
                                        mood: mood,
                                        size: 26,
                                        tiltAngle: mood.index.isEven
                                            ? -0.08
                                            : 0.08,
                                      ),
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

/// Cat mood PNG icon for calendar days and mood selector pills.
class CatMoodIcon extends StatelessWidget {
  const CatMoodIcon({
    super.key,
    required this.mood,
    this.size = 48,
    this.tiltAngle = 0,
  });

  final DayMood mood;
  final double size;
  final double tiltAngle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tiltAngle,
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          mood.assetPath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
