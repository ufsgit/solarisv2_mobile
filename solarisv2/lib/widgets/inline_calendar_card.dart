import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';

class InlineCalendarCard extends StatefulWidget {
  const InlineCalendarCard({
    super.key,
    required this.initialDate,
    required this.onCancel,
    required this.onSetDate,
  });

  final DateTime initialDate;
  final VoidCallback onCancel;
  final ValueChanged<DateTime> onSetDate;

  @override
  State<InlineCalendarCard> createState() => _InlineCalendarCardState();
}

class _InlineCalendarCardState extends State<InlineCalendarCard> {
  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  static const List<String> _monthNames = [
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

  static const List<String> _shortMonths = [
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

  static const List<String> _weekdays = [
    'Su',
    'Mo',
    'Tu',
    'We',
    'Th',
    'Fr',
    'Sa',
  ];

  static const List<String> _fullWeekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  Future<void> _pickYear() async {
    final currentYear = DateTime.now().year;
    final years = List.generate(11, (i) => currentYear - 2 + i);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: 280,
            child: ListView.builder(
              itemCount: years.length,
              itemBuilder: (context, index) {
                final year = years[index];
                final isSelected = year == _displayedMonth.year;
                return ListTile(
                  title: Text(
                    '$year',
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_rounded, color: AppColors.primary)
                      : null,
                  onTap: () {
                    setState(() {
                      _displayedMonth = DateTime(year, _displayedMonth.month);
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  List<_CalendarDay> _buildDays() {
    final firstOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month);
    final leadingEmpty = firstOfMonth.weekday % 7; // Sunday = 0
    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;
    final prevMonthDays = DateTime(
      _displayedMonth.year,
      _displayedMonth.month,
      0,
    ).day;

    final result = <_CalendarDay>[];

    for (var i = leadingEmpty - 1; i >= 0; i--) {
      final day = prevMonthDays - i;
      result.add(
        _CalendarDay(
          date: DateTime(_displayedMonth.year, _displayedMonth.month - 1, day),
          inCurrentMonth: false,
        ),
      );
    }

    for (var day = 1; day <= daysInMonth; day++) {
      result.add(
        _CalendarDay(
          date: DateTime(_displayedMonth.year, _displayedMonth.month, day),
          inCurrentMonth: true,
        ),
      );
    }

    var nextDay = 1;
    while (result.length % 7 != 0) {
      result.add(
        _CalendarDay(
          date: DateTime(
            _displayedMonth.year,
            _displayedMonth.month + 1,
            nextDay++,
          ),
          inCurrentMonth: false,
        ),
      );
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final days = _buildDays();
    final monthName = _monthNames[_displayedMonth.month - 1];
    final weekdayLabel = _fullWeekdays[_selectedDate.weekday - 1];
    final shortMonth = _shortMonths[_selectedDate.month - 1];
    final navBtnSize = Responsive.w(0.085, min: 30, max: 38);
    final cellSize = Responsive.w(0.09, min: 32, max: 40);

    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      padding: EdgeInsets.all(Responsive.w(0.04, min: 14, max: 20)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          monthName,
                          style: TextStyle(
                            fontSize: Responsive.sp(16, min: 14.5, max: 18),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _pickYear,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_displayedMonth.year}',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      13,
                                      min: 12,
                                      max: 14.5,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.arrow_drop_down_rounded,
                                  size: 18,
                                  color: AppColors.textPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$weekdayLabel, $shortMonth ${_selectedDate.day}',
                      style: TextStyle(
                        fontSize: Responsive.sp(12.5, min: 11.5, max: 14),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _MonthNavButton(
                icon: Icons.chevron_left_rounded,
                size: navBtnSize,
                onTap: () => _changeMonth(-1),
              ),
              const SizedBox(width: 8),
              _MonthNavButton(
                icon: Icons.chevron_right_rounded,
                size: navBtnSize,
                onTap: () => _changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(7, (index) {
              final isSunday = index == 0;
              return Expanded(
                child: Center(
                  child: Text(
                    _weekdays[index],
                    style: TextStyle(
                      fontSize: Responsive.sp(12.5, min: 11, max: 13.5),
                      fontWeight: FontWeight.w600,
                      color: isSunday
                          ? const Color(0xFFEF4444)
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 2,
            ),
            itemBuilder: (context, index) {
              final item = days[index];
              final isSelected =
                  item.date.year == _selectedDate.year &&
                  item.date.month == _selectedDate.month &&
                  item.date.day == _selectedDate.day;
              final isSunday = item.date.weekday == DateTime.sunday;

              Color textColor;
              if (isSelected) {
                textColor = Colors.white;
              } else if (!item.inCurrentMonth) {
                textColor = AppColors.textMuted;
              } else if (isSunday) {
                textColor = const Color(0xFFEF4444);
              } else {
                textColor = AppColors.textPrimary;
              }

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDate = item.date;
                    if (!item.inCurrentMonth) {
                      _displayedMonth = DateTime(
                        item.date.year,
                        item.date.month,
                      );
                    }
                  });
                },
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: cellSize,
                    height: cellSize,
                    decoration: BoxDecoration(
                      color:
                          isSelected ? AppColors.primary : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${item.date.day}',
                      style: TextStyle(
                        fontSize: Responsive.sp(13.5, min: 12, max: 15),
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: widget.onCancel,
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: Responsive.sp(13.5, min: 12.5, max: 15),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => widget.onSetDate(_selectedDate),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.w(0.055, min: 18, max: 24),
                    vertical: 10,
                  ),
                ),
                child: Text(
                  'Set Date',
                  style: TextStyle(
                    fontSize: Responsive.sp(13.5, min: 12.5, max: 15),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * 0.62, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _CalendarDay {
  const _CalendarDay({required this.date, required this.inCurrentMonth});

  final DateTime date;
  final bool inCurrentMonth;
}
