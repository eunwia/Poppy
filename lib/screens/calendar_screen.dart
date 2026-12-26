import 'package:flutter/services.dart';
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

  Future<void> _openDayMoodDialog(DateTime date) async {
    setState(() => _selectedDate = date);
    await showDialog<void>(
      context: context,
      builder: (_) => _DayMoodDialog(
        store: widget.store,
        date: date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final year = _visibleMonth.year;
    final month = _visibleMonth.month;
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingBlanks = firstDay.weekday % 7;
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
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
                    return const Expanded(child: SizedBox(height: 70));
                  }

                  final date = DateTime(year, month, dayNum);
                  final mood = widget.store.moodForDate(date);
                  final isSelected = date.year == _selectedDate.year &&
                      date.month == _selectedDate.month &&
                      date.day == _selectedDate.day;
                  final tilt = ((dayNum * 7 % 5) - 2) * 0.07;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _openDayMoodDialog(date),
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
            const SizedBox(height: 6),
            // Compact legend container at the bottom.
            PoppyCard(
              color: PoppyColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              borderRadius: 18,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: DayMood.values.map((mood) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CatMoodIcon(
                        mood: mood,
                        size: 20,
                        tiltAngle: mood.index.isEven ? -0.07 : 0.07,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        mood.label,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: PoppyColors.ink,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayMoodDialog extends StatefulWidget {
  const _DayMoodDialog({
    required this.store,
    required this.date,
  });

  final PoppyStore store;
  final DateTime date;

  @override
  State<_DayMoodDialog> createState() => _DayMoodDialogState();
}

class _DayMoodDialogState extends State<_DayMoodDialog> {
  DayMood? _selectedMood;
  late final TextEditingController _noteController;
  late final TextEditingController _paycheckController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedMood = widget.store.moodForDate(widget.date);
    _noteController = TextEditingController(
      text: widget.store.noteForDate(widget.date),
    );
    final existingAmount = widget.store.paydayAmountForDate(widget.date);
    _paycheckController = TextEditingController(
      text: existingAmount == null
          ? ''
          : ((existingAmount - existingAmount.truncateToDouble()).abs() < 0.005
              ? existingAmount.toStringAsFixed(0)
              : existingAmount.toStringAsFixed(2)),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    _paycheckController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final rawAmount = _paycheckController.text.trim().replaceAll(',', '');
    final parsedAmount =
        _selectedMood == DayMood.payDay ? double.tryParse(rawAmount) : null;

    if (_selectedMood == DayMood.payDay &&
        (parsedAmount == null || parsedAmount <= 0)) {
      setState(() => _errorText = 'Please enter your paycheck amount.');
      return;
    }

    await widget.store.setDayMood(
      widget.date,
      _selectedMood,
      note: _noteController.text,
      paycheckAmount: parsedAmount,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _clear() async {
    final confirmed = await showPoppyConfirmDialog(
      context,
      title: 'Clear day?',
      message:
          'Remove the status, note, and any payday entry for ${formatShortDate(widget.date)}?',
      confirmLabel: 'Clear',
    );
    if (!confirmed || !mounted) return;
    await widget.store.setDayMood(widget.date, null);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final hasExisting = widget.store.moodForDate(widget.date) != null;

    return Dialog(
      backgroundColor: PoppyColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatShortDate(widget.date),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  if (hasExisting)
                    IconButton(
                      onPressed: _clear,
                      tooltip: 'Clear',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: PoppyColors.red,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: DayMood.values.map((mood) {
                  final active = _selectedMood == mood;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedMood = mood;
                      _errorText = null;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: active ? mood.color : PoppyColors.inputBg,
                        borderRadius: BorderRadius.circular(16),
                        border: active
                            ? Border.all(color: PoppyColors.ink, width: 1.5)
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CatMoodIcon(
                            mood: mood,
                            size: 28,
                            tiltAngle: mood.index.isEven ? -0.07 : 0.07,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            mood.label,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 14,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                              color: PoppyColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Note (optional)',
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: PoppyColors.navBlue,
                      width: 1.6,
                    ),
                  ),
                ),
              ),
              if (_selectedMood == DayMood.payDay) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _paycheckController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  style: Theme.of(context).textTheme.titleMedium,
                  onChanged: (_) {
                    if (_errorText != null) {
                      setState(() => _errorText = null);
                    }
                  },
                  decoration: InputDecoration(
                    prefixText: '₱ ',
                    prefixStyle: Theme.of(context).textTheme.titleMedium,
                    hintText: 'Paycheck amount',
                    hintStyle: TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w400,
                      color: PoppyColors.mutedInk.withValues(alpha: 0.65),
                    ),
                    filled: true,
                    fillColor: PoppyColors.softYellow.withValues(alpha: 0.55),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: PoppyColors.ink,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText!,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    color: PoppyColors.red,
                    fontWeight: FontWeight.w600,
                  ),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: PoppyButton(
                      label: 'Save',
                      color: PoppyColors.yellow,
                      textColor: PoppyColors.ink,
                      height: 46,
                      onPressed: _selectedMood == null ? null : _save,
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
          cacheWidth: (size * 3).round(),
        ),
      ),
    );
  }
}
