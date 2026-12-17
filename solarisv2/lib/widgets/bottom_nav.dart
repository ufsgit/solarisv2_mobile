import 'package:flutter/material.dart';
import '../dashboard/dashboard_page.dart';
import '../new_booking/new_booking_page_view.dart';
import '../report/report_page.dart';
import '../settings/settings_page.dart';
import '../Home/home_view.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<HomePageState> _homeKey = GlobalKey<HomePageState>();
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    HomePage(key: _homeKey),
    const DashboardPage(),
    const ReportPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        titleSpacing: 20,
        title: const Text(
          'Solaris',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          if (_selectedIndex == 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Material(
                color: AppColors.primarySoft,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () async {
                    await Navigator.of(context).push(
                      PageRouteBuilder<void>(
                        transitionDuration: const Duration(milliseconds: 420),
                        reverseTransitionDuration: const Duration(
                          milliseconds: 320,
                        ),
                        pageBuilder: (_, _, _) => const NewBookingPage(),
                        transitionsBuilder: (_, animation, _, child) {
                          final curved = CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOutCubic,
                            reverseCurve: Curves.easeInOutCubic,
                          );
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, -1),
                              end: Offset.zero,
                            ).animate(curved),
                            child: RepaintBoundary(child: child),
                          );
                        },
                      ),
                    );
                    _homeKey.currentState?.refreshLeads();
                  },
                  child: SizedBox(
                    width: Responsive.w(0.102, min: 36, max: 44),
                    height: Responsive.w(0.102, min: 36, max: 44),
                    child: Icon(
                      Icons.add,
                      color: AppColors.primaryDark,
                      size: Responsive.w(0.056, min: 20, max: 24),
                    ),
                  ),
                ),
              ),
            ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: Stack(
        children: [
          IndexedStack(index: _selectedIndex, children: _pages),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: _FloatingBottomNav(
                selectedIndex: _selectedIndex,
                onTap: (index) {
                  final returningToLeads = _selectedIndex != 0 && index == 0;
                  setState(() => _selectedIndex = index);
                  if (returningToLeads) {
                    _homeKey.currentState?.refreshLeads();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingBottomNav extends StatefulWidget {
  const _FloatingBottomNav({required this.selectedIndex, required this.onTap});

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  State<_FloatingBottomNav> createState() => _FloatingBottomNavState();
}

class _FloatingBottomNavState extends State<_FloatingBottomNav> {
  double? _dragLeft;

  static const List<_NavItemData> _items = [
    _NavItemData(
      label: 'leads',
      icon: Icons.bar_chart_rounded,
      activeIcon: Icons.bar_chart_rounded,
    ),
    _NavItemData(
      label: 'Dashboard',
      icon: Icons.today_outlined,
      activeIcon: Icons.today_outlined,
    ),
    _NavItemData(label: 'Customer', assetPath: 'assets/icons/customers.png'),
    _NavItemData(label: 'Task', assetPath: 'assets/icons/task.png'),
  ];

  void _finishDrag(double tabWidth) {
    final dragLeft = _dragLeft;
    if (dragLeft == null) return;
    final nearestIndex = (dragLeft / tabWidth).round().clamp(
      0,
      _items.length - 1,
    );
    setState(() => _dragLeft = null);
    widget.onTap(nearestIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / _items.length;
          final maxLeft = constraints.maxWidth - tabWidth;
          final isDragging = _dragLeft != null;
          final currentLeft = _dragLeft ?? (widget.selectedIndex * tabWidth);
          final highlightedIndex = isDragging
              ? (currentLeft / tabWidth).round().clamp(0, _items.length - 1)
              : widget.selectedIndex;

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (details) {
              setState(() {
                _dragLeft = (details.localPosition.dx - tabWidth / 2).clamp(
                  0.0,
                  maxLeft,
                );
              });
            },
            onHorizontalDragUpdate: (details) {
              setState(() {
                final base = _dragLeft ?? (widget.selectedIndex * tabWidth);
                _dragLeft = (base + details.delta.dx).clamp(0.0, maxLeft);
              });
            },
            onHorizontalDragEnd: (_) => _finishDrag(tabWidth),
            onHorizontalDragCancel: () => _finishDrag(tabWidth),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: isDragging
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  left: currentLeft,
                  top: 0,
                  bottom: 0,
                  width: tabWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: AppColors.primaryBorder.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(_items.length, (index) {
                    final item = _items[index];
                    final isSelected = index == highlightedIndex;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedScale(
                                scale: isSelected ? 1.08 : 1.0,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                child: item.assetPath != null
                                    ? Image.asset(
                                        item.assetPath!,
                                        width: 22,
                                        height: 22,
                                        color: isSelected
                                            ? AppColors.primaryDark
                                            : AppColors.textSecondary,
                                      )
                                    : Icon(
                                        isSelected
                                            ? item.activeIcon
                                            : item.icon,
                                        size: 22,
                                        color: isSelected
                                            ? AppColors.primaryDark
                                            : AppColors.textSecondary,
                                      ),
                              ),
                              const SizedBox(height: 3),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primaryDark
                                      : AppColors.textSecondary,
                                ),
                                child: Text(item.label),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.label,
    this.icon,
    this.activeIcon,
    this.assetPath,
  });

  final String label;
  final IconData? icon;
  final IconData? activeIcon;
  final String? assetPath;
}
