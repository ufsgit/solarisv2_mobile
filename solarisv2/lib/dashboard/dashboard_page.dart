import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedFilterIndex = 0;

  static const List<String> _filters = [
    'All Time',
    'Current Month',
    'Last 30 Days',
    'Custom',
  ];

  static const List<_MetricData> _metrics = [
    _MetricData(
      title: 'New Booking',
      count: '1',
      subtitle: 'New bookings all time',
      icon: Icons.person_add_alt_1_outlined,
      accentColor: Color(0xFF84CC16),
      backgroundColor: Color(0xFFF7FEE7),
      borderColor: Color(0xFFE4F7C5),
    ),
    _MetricData(
      title: 'Pending',
      count: '15',
      subtitle: 'Pending follow-ups all time',
      icon: Icons.hourglass_empty_rounded,
      accentColor: Color(0xFF9333EA),
      backgroundColor: Color(0xFFFAF5FF),
      borderColor: Color(0xFFEDE9FE),
    ),
    _MetricData(
      title: 'Completed',
      count: '6',
      subtitle: 'Completed orders all time',
      icon: Icons.check_circle_outline_rounded,
      accentColor: Color(0xFF22C55E),
      backgroundColor: Color(0xFFF0FDF4),
      borderColor: Color(0xFFDCFCE7),
    ),
    _MetricData(
      title: 'Scheduled',
      count: '11',
      subtitle: 'Scheduled visits all time',
      icon: Icons.calendar_today_outlined,
      accentColor: Color(0xFFF59E0B),
      backgroundColor: Color(0xFFFFFBEB),
      borderColor: Color(0xFFFEF3C7),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = index == _selectedFilterIndex;
                final isCustom = _filters[index] == 'Custom';

                return GestureDetector(
                  onTap: () => setState(() => _selectedFilterIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primarySoft
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryBorder
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isCustom) ...[
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                            color: isSelected
                                ? AppColors.primaryDark
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          _filters[index],
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primaryDark
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _metrics.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              return _MetricCard(metric: _metrics[index]);
            },
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _MetricData metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: metric.backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: metric.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            metric.icon,
            color: metric.accentColor,
            size: 24,
          ),
          const Spacer(),
          Text(
            metric.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            metric.count,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: metric.accentColor,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            metric.subtitle,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.title,
    required this.count,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
    required this.borderColor,
  });

  final String title;
  final String count;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
  final Color borderColor;
}
