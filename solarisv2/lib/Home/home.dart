import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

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

    return Container(
      color: AppColors.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.textSecondary,
                          size: 21,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: _statusFilter == 'All'
                      ? AppColors.surfaceMuted
                      : AppColors.primaryLight,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _showFilterSheet,
                    child: SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(
                        Icons.tune,
                        color: _statusFilter == 'All'
                            ? AppColors.textPrimary
                            : AppColors.primaryDark,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 110),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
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

    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: avatarBg,
              child: Icon(Icons.person, color: avatarFg, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusFg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          item.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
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
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  constraints: const BoxConstraints(maxWidth: 120),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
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
