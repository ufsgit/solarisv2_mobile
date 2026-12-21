import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Formats a [DateTime] as `DD-MM-YYYY` (or [fallback] when null).
String formatDateDmy(DateTime? dt, {String fallback = 'DD-MM-YYYY'}) {
  if (dt == null) return fallback;
  final dd = dt.day.toString().padLeft(2, '0');
  final mm = dt.month.toString().padLeft(2, '0');
  final yyyy = dt.year.toString().padLeft(4, '0');
  return '$dd-$mm-$yyyy';
}

/// Normalizes common API date strings (`YYYY-MM-DD` or `DD/MM/YYYY`) to `DD-MM-YYYY`.
String formatDateDmyFromString(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return trimmed;
  final slashParts = trimmed.split('/');
  if (slashParts.length == 3 && slashParts[2].length == 4) {
    return '${slashParts[0].padLeft(2, '0')}-${slashParts[1].padLeft(2, '0')}-${slashParts[2]}';
  }
  final parsed = DateTime.tryParse(trimmed);
  if (parsed != null) return formatDateDmy(parsed);
  return trimmed;
}

/// Universal inline dropdown calendar that expands smoothly beneath a date field
/// and auto-scrolls into view when opened.
class InlineCalendarDropdown extends StatefulWidget {
  const InlineCalendarDropdown({
    super.key,
    required this.expanded,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    required this.onDateSelected,
    required this.onCancel,
    this.margin = const EdgeInsets.only(top: 10),
  });

  final bool expanded;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onCancel;
  final EdgeInsetsGeometry margin;

  @override
  State<InlineCalendarDropdown> createState() => _InlineCalendarDropdownState();
}

class _InlineCalendarDropdownState extends State<InlineCalendarDropdown> {
  final GlobalKey _calendarKey = GlobalKey();

  @override
  void didUpdateWidget(covariant InlineCalendarDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.expanded && widget.expanded) {
      _scrollIntoViewAfterExpand();
    }
  }

  void _scrollIntoViewAfterExpand() {
    Future<void>.delayed(const Duration(milliseconds: 320), () async {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !widget.expanded) return;
      final ctx = _calendarKey.currentContext;
      if (ctx == null || !ctx.mounted) return;
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: 0.12,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(
      (widget.firstDate ?? DateTime(now.year - 5)).year,
      (widget.firstDate ?? DateTime(now.year - 5)).month,
      (widget.firstDate ?? DateTime(now.year - 5)).day,
    );
    final last = DateTime(
      (widget.lastDate ?? DateTime(now.year + 5, 12, 31)).year,
      (widget.lastDate ?? DateTime(now.year + 5, 12, 31)).month,
      (widget.lastDate ?? DateTime(now.year + 5, 12, 31)).day,
    );

    var initial = widget.initialDate ?? now;
    initial = DateTime(initial.year, initial.month, initial.day);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: widget.expanded
          ? Padding(
              key: _calendarKey,
              padding: widget.margin,
              child: _CalendarCard(
                initialDate: initial,
                firstDate: first,
                lastDate: last,
                onConfirm: widget.onDateSelected,
                onCancel: widget.onCancel,
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// Opens a universal anchored calendar dropdown below [anchorContext] (or
/// flips above if there isn't enough space below).
Future<DateTime?> showCalendarDropdown({
  required BuildContext context,
  BuildContext? anchorContext,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final now = DateTime.now();
  final first = DateTime(
    (firstDate ?? DateTime(now.year - 5)).year,
    (firstDate ?? DateTime(now.year - 5)).month,
    (firstDate ?? DateTime(now.year - 5)).day,
  );
  final last = DateTime(
    (lastDate ?? DateTime(now.year + 5, 12, 31)).year,
    (lastDate ?? DateTime(now.year + 5, 12, 31)).month,
    (lastDate ?? DateTime(now.year + 5, 12, 31)).day,
  );

  var initial = initialDate ?? now;
  initial = DateTime(initial.year, initial.month, initial.day);
  if (initial.isBefore(first)) initial = first;
  if (initial.isAfter(last)) initial = last;

  final mq = MediaQuery.of(context);
  final screen = mq.size;
  final cardWidth = (screen.width - 32).clamp(260.0, 368.0);
  const estimatedHeight = 400.0;

  Rect? anchorRect;
  final targetCtx = anchorContext ?? context;
  final box = targetCtx.findRenderObject() as RenderBox?;
  final overlay =
      Overlay.of(targetCtx).context.findRenderObject() as RenderBox?;
  if (box != null && overlay != null && box.hasSize) {
    final topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);
    anchorRect = topLeft & box.size;
  }

  final minTop = mq.padding.top + 8;
  final maxBottom = screen.height - mq.padding.bottom - 8;

  late final double top;
  late final bool dropDownward;
  if (anchorRect != null) {
    final spaceBelow = maxBottom - (anchorRect.bottom + 6);
    final spaceAbove = (anchorRect.top - 6) - minTop;
    if (spaceBelow >= estimatedHeight || spaceBelow >= spaceAbove) {
      dropDownward = true;
      top = (anchorRect.bottom + 6).clamp(
        minTop,
        (maxBottom - estimatedHeight).clamp(minTop, maxBottom),
      );
    } else {
      dropDownward = false;
      top = (anchorRect.top - 6 - estimatedHeight).clamp(
        minTop,
        (maxBottom - estimatedHeight).clamp(minTop, maxBottom),
      );
    }
  } else {
    dropDownward = true;
    top = ((screen.height - estimatedHeight) / 2).clamp(minTop, maxBottom);
  }

  final left = anchorRect != null
      ? (anchorRect.right - cardWidth).clamp(
          16.0,
          screen.width - cardWidth - 16,
        )
      : (screen.width - cardWidth) / 2;

  return showGeneralDialog<DateTime>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss calendar',
    barrierColor: Colors.black.withValues(alpha: 0.08),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (dialogContext, _, _) => Stack(
      children: [
        Positioned(
          top: top,
          left: left,
          width: cardWidth,
          child: Material(
            color: Colors.transparent,
            child: _CalendarCard(
              initialDate: initial,
              firstDate: first,
              lastDate: last,
            ),
          ),
        ),
      ],
    ),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          alignment: dropDownward
              ? Alignment.topCenter
              : Alignment.bottomCenter,
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _CalendarCard extends StatefulWidget {
  const _CalendarCard({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.onConfirm,
    this.onCancel,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime>? onConfirm;
  final VoidCallback? onCancel;

  @override
  State<_CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends State<_CalendarCard> {
  static const _months = [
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
  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const _weekdaysFull = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _weekdaysShort = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

  late DateTime _selectedDate = widget.initialDate;
  late DateTime _displayedMonth = DateTime(
    widget.initialDate.year,
    widget.initialDate.month,
  );
  bool _pickingYear = false;

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isInRange(DateTime d) =>
      !d.isBefore(widget.firstDate) && !d.isAfter(widget.lastDate);

  void _changeMonth(int delta) {
    final next = DateTime(_displayedMonth.year, _displayedMonth.month + delta);
    final firstMonth = DateTime(widget.firstDate.year, widget.firstDate.month);
    final lastMonth = DateTime(widget.lastDate.year, widget.lastDate.month);
    if (next.isBefore(firstMonth) || next.isAfter(lastMonth)) return;
    HapticFeedback.selectionClick();
    setState(() => _displayedMonth = next);
  }

  List<DateTime> _buildGridDays() {
    final firstOfMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month,
      1,
    );
    // DateTime.weekday: Mon=1..Sun=7 -> Sunday-first offset is weekday % 7.
    final leadingDays = firstOfMonth.weekday % 7;
    final start = firstOfMonth.subtract(Duration(days: leadingDays));
    return List.generate(
      42,
      (i) => DateTime(start.year, start.month, start.day + i),
    );
  }

  String _formatSubtitle(DateTime dt) {
    final dayName = _weekdaysFull[dt.weekday - 1];
    final monthName = _shortMonths[dt.month - 1];
    return '$dayName, $monthName ${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = _buildGridDays();

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _months[_displayedMonth.month - 1],
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _pickingYear = !_pickingYear);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${_displayedMonth.year}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    _pickingYear
                                        ? CupertinoIcons.chevron_up
                                        : CupertinoIcons.chevron_down,
                                    size: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatSubtitle(_selectedDate),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_pickingYear) ...[
                  _NavArrowButton(
                    icon: CupertinoIcons.chevron_left,
                    onTap: () => _changeMonth(-1),
                  ),
                  const SizedBox(width: 8),
                  _NavArrowButton(
                    icon: CupertinoIcons.chevron_right,
                    onTap: () => _changeMonth(1),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            if (_pickingYear)
              _buildYearGrid()
            else ...[
              Row(
                children: List.generate(7, (index) {
                  final isSunday = index == 0;
                  return Expanded(
                    child: Center(
                      child: Text(
                        _weekdaysShort[index],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSunday
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              for (var week = 0; week < 6; week++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: List.generate(7, (dayIndex) {
                      final date = days[week * 7 + dayIndex];
                      final isCurrentMonth =
                          date.month == _displayedMonth.month;
                      final isSelected = _isSameDay(date, _selectedDate);
                      final isToday = _isSameDay(date, today);
                      final isSunday = dayIndex == 0;
                      final enabled = _isInRange(date);

                      Color textColor;
                      if (isSelected) {
                        textColor = Colors.white;
                      } else if (!enabled || !isCurrentMonth) {
                        textColor = AppColors.textMuted.withValues(alpha: 0.6);
                      } else if (isSunday) {
                        textColor = AppColors.primary;
                      } else {
                        textColor = AppColors.textPrimary;
                      }

                      return Expanded(
                        child: Center(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: enabled
                                ? () {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _selectedDate = date;
                                      if (!isCurrentMonth) {
                                        _displayedMonth = DateTime(
                                          date.year,
                                          date.month,
                                        );
                                      }
                                    });
                                  }
                                : null,
                            child: Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : isToday
                                    ? AppColors.primarySoft
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${date.day}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected || isCurrentMonth
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    if (widget.onCancel != null) {
                      widget.onCancel!();
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    if (widget.onConfirm != null) {
                      widget.onConfirm!(_selectedDate);
                    } else {
                      Navigator.of(context).pop(_selectedDate);
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Set Date',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYearGrid() {
    final years = List<int>.generate(
      widget.lastDate.year - widget.firstDate.year + 1,
      (i) => widget.firstDate.year + i,
    );
    return SizedBox(
      height: 240,
      child: GridView.builder(
        itemCount: years.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.2,
        ),
        itemBuilder: (_, index) {
          final year = years[index];
          final isCurrent = year == _displayedMonth.year;
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _displayedMonth = DateTime(year, _displayedMonth.month);
                _pickingYear = false;
              });
            },
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isCurrent ? AppColors.primary : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$year',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isCurrent ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavArrowButton extends StatelessWidget {
  const _NavArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 15, color: AppColors.textPrimary),
      ),
    );
  }
}
