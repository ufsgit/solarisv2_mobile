import 'package:flutter/material.dart';
import '../follow_up/follow_up_page.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'All';

  static const List<_BookingItem> _items = [
    _BookingItem(
      name: 'a',
      status: 'New',
      location: 'Karunagappally',
      date: '12/02/2026',
      role: 'Branch Head - ...',
    ),
    _BookingItem(
      name: 'testing',
      status: 'New',
      location: 'Chevayur',
      date: '30/11/2026',
      role: 'Branch Head - ...',
    ),
    _BookingItem(
      name: 'test',
      status: 'New',
      location: 'Balussery',
      date: '30/11/2026',
      role: 'Branch Head - ...',
    ),
    _BookingItem(
      name: 'Gh',
      status: 'New',
      location: 'Malappuram',
      date: '28/11/2026',
      role: 'customer',
    ),
    _BookingItem(
      name: 'Rehim',
      status: 'Scheduled',
      location: 'Chalakudy',
      date: '29/11/2026',
      role: 'Branch Hea...',
    ),
    _BookingItem(
      name: 'midfun',
      status: 'Scheduled',
      location: 'Anchal',
      date: '10/12/2026',
      role: 'Branch Hea...',
    ),
    _BookingItem(
      name: 'Shan',
      status: 'New',
      location: 'Chevayur',
      date: '28/11/2026',
      role: 'Branch Head - ...',
    ),
    _BookingItem(
      name: 'test',
      status: 'New',
      location: 'Ambalapuzha',
      date: '27/11/2026',
      role: 'Company Exec...',
    ),
    _BookingItem(
      name: 'Sudheesh A.S',
      status: 'New',
      location: 'Ambalapuzha',
      date: '27/11/2026',
      role: 'Company Exec...',
    ),
    _BookingItem(
      name: 'Arun',
      status: 'Scheduled',
      location: 'Ayur',
      date: '26/11/2026',
      role: 'Branch Hea...',
    ),
  ];

  List<_BookingItem> get _filteredItems {
    return _items.where((item) {
      final matchesStatus =
          _statusFilter == 'All' || item.status == _statusFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.location.toLowerCase().contains(q) ||
          item.role.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter by Status',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: ['All', 'New', 'Scheduled'].map((status) {
                    final selected = _statusFilter == status;
                    return ChoiceChip(
                      label: Text(status),
                      selected: selected,
                      selectedColor: AppColors.primaryLight,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                      onSelected: (_) {
                        setState(() => _statusFilter = status);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;
    final hPad = Responsive.w(0.04, min: 14, max: 22);
    final controlSize = Responsive.w(0.118, min: 42, max: 50);
    final iconSize = Responsive.w(0.052, min: 18, max: 23);

    return Container(
      color: AppColors.surface,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              hPad,
              Responsive.h(0.016, min: 10, max: 18),
              hPad,
              Responsive.h(0.012, min: 8, max: 14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: controlSize,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(controlSize / 2),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      style: TextStyle(
                        fontSize: Responsive.sp(15, min: 13.5, max: 16.5),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: Responsive.sp(15, min: 13.5, max: 16.5),
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.textSecondary,
                          size: iconSize,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: (controlSize - 22) / 2,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: Responsive.w(0.025, min: 8, max: 14)),
                Material(
                  color: _statusFilter == 'All'
                      ? AppColors.surfaceMuted
                      : AppColors.primaryLight,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _showFilterSheet,
                    child: SizedBox(
                      width: controlSize,
                      height: controlSize,
                      child: Icon(
                        Icons.tune,
                        color: _statusFilter == 'All'
                            ? AppColors.textPrimary
                            : AppColors.primaryDark,
                        size: iconSize,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.only(
                bottom: Responsive.h(0.13, min: 96, max: 124),
              ),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                indent: hPad,
                endIndent: hPad,
                color: AppColors.surfaceMuted,
              ),
              itemBuilder: (context, index) {
                return _BookingRow(item: filtered[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({required this.item});

  final _BookingItem item;

  @override
  Widget build(BuildContext context) {
    final isScheduled = item.status == 'Scheduled';
    final avatarBg = isScheduled
        ? const Color(0xFFEDE9FE)
        : AppColors.primaryLight;
    final avatarFg = isScheduled ? const Color(0xFF7C3AED) : AppColors.primary;
    final statusBg = isScheduled
        ? const Color(0xFFEDE9FE)
        : AppColors.primaryLight;
    final statusFg = isScheduled
        ? const Color(0xFF6D28D9)
        : AppColors.primaryDark;

    final hPad = Responsive.w(0.04, min: 14, max: 22);
    final vPad = Responsive.h(0.014, min: 10, max: 16);
    final avatarRadius = Responsive.w(0.056, min: 20, max: 25);
    final arrowButtonSize = Responsive.w(0.072, min: 26, max: 32);
    final arrowIconSize = Responsive.w(0.04, min: 14, max: 18);

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 490),
            reverseTransitionDuration: const Duration(milliseconds: 280),
            pageBuilder: (_, _, _) =>
                FollowUpPage(leadName: item.name, initialStatus: item.status),
            transitionsBuilder: (_, animation, _, child) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOutCubic,
                reverseCurve: Curves.easeInOutCubic,
              );
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1, 0),    
                  end: Offset.zero,
                ).animate(curved),
                child: RepaintBoundary(child: child),
              );
            },
          ),
        );      
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
        child: Row(
          children: [
            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: avatarBg,
              child: Icon(Icons.person, color: avatarFg, size: avatarRadius),
            ),
            SizedBox(width: Responsive.w(0.035, min: 12, max: 18)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.sp(16, min: 14.5, max: 17.5),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(0.022, min: 7, max: 10),
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.status,
                          style: TextStyle(
                            fontSize: Responsive.sp(12, min: 11, max: 13),
                            fontWeight: FontWeight.w600,
                            color: statusFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.date,
                  style: TextStyle(
                    fontSize: Responsive.sp(12, min: 11, max: 13),
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: arrowButtonSize,
                  height: arrowButtonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryBorder),
                  ),
                  child: Icon(
                    Icons.arrow_forward_outlined,
                    size: arrowIconSize,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingItem {
  const _BookingItem({
    required this.name,
    required this.status,
    required this.location,
    required this.date,
    required this.role,
  });

  final String name;
  final String status;
  final String location;
  final String date;
  final String role;
}
