import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../Home/home_view.dart';
import '../dashboard/dashboard_page.dart';
import '../new_booking/new_booking_page_view.dart';
import '../report/report_page.dart';
import '../task/task_page.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/tactile_scale.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<HomePageState> _homeKey = GlobalKey<HomePageState>();
  final GlobalKey<TaskPageState> _taskKey = GlobalKey<TaskPageState>();
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);

  late final List<Widget> _pages = [
    HomePage(key: _homeKey),
    const DashboardPage(),
    TaskPage(key: _taskKey),
    const ReportPage(),
  ];

  @override
  void dispose() {
    _selectedIndex.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_selectedIndex.value == index) return;
    final returningToLeads = index == 0;
    _selectedIndex.value = index;
    if (returningToLeads) {
      _homeKey.currentState?.refreshLeads();
    }
  }

  Future<void> _onFabPressed() async {
    if (_selectedIndex.value == 2) {
      await _taskKey.currentState?.openCreateTask();
      return;
    }
    await _openNewBooking();
  }

  Future<void> _openNewBooking() async {
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) => const NewBookingPage(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: const Cubic(0.32, 0.72, 0, 1),
            reverseCurve: const Cubic(0.32, 0.72, 0, 1),
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: RepaintBoundary(child: child),
          );
        },
      ),
    );
    _homeKey.currentState?.refreshLeads();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: ValueListenableBuilder<int>(
              valueListenable: _selectedIndex,
              builder: (context, index, _) =>
                  IndexedStack(index: index, children: _pages),
            ),
          ),
          Positioned(
            right: Responsive.w(0.04, min: 12, max: 22),
            bottom:
                Responsive.h(0.016, min: 10, max: 18) +
                Responsive.r(74, min: 68, max: 84),
            child: SafeArea(
              top: false,
              child: TactileScale(
                onTap: _onFabPressed,
                enableHaptic: true,
                pressedScale: 0.92,
                borderRadius: BorderRadius.circular(32),
                child: Container(
                  width: Responsive.r(56, min: 48, max: 62),
                  height: Responsive.r(56, min: 48, max: 62),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4F46E5).withValues(alpha: 0.32),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: Responsive.r(28, min: 24, max: 32),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: Responsive.w(0.04, min: 12, max: 22),
            right: Responsive.w(0.04, min: 12, max: 22),
            bottom: Responsive.h(0.016, min: 10, max: 18),
            child: SafeArea(
              top: false,
              child: ValueListenableBuilder<int>(
                valueListenable: _selectedIndex,
                builder: (context, index, _) => _FloatingBottomNav(
                  selectedIndex: index,
                  onTap: _onTabSelected,
                ),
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

class _FloatingBottomNavState extends State<_FloatingBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pillController =
      AnimationController.unbounded(vsync: this);
  late final ValueNotifier<int> _highlightedIndex = ValueNotifier<int>(
    widget.selectedIndex,
  );

  double _tabWidth = 0;
  double _rawDragLeft = 0;
  bool _isDragging = false;

  static const List<_NavItemData> _items = [
    _NavItemData(
      label: 'leads',
      icon: Icons.bar_chart_rounded,
      activeIcon: Icons.bar_chart_rounded,
    ),
    _NavItemData(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
    ),
    _NavItemData(label: 'Task', assetPath: 'assets/icons/task.png'),
    _NavItemData(label: 'Customer', assetPath: 'assets/icons/customers.png'),
  ];

  // Critically damped spring for button taps (no overshoot); under-damped for drag release.
  static final SpringDescription _tapSpring =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 420.0,
        ratio: 1.0,
      );
  static final SpringDescription _dragSpring =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 380.0,
        ratio: 0.82,
      );

  @override
  void didUpdateWidget(covariant _FloatingBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex && !_isDragging) {
      _highlightedIndex.value = widget.selectedIndex;
      if (_tabWidth > 0) {
        _animatePillTo(widget.selectedIndex * _tabWidth, spring: _tapSpring);
      }
    }
  }

  @override
  void dispose() {
    _pillController.dispose();
    _highlightedIndex.dispose();
    super.dispose();
  }

  double _rubberBand(double value, double maxBound) {
    if (value < 0) {
      final overshoot = -value;
      return -((overshoot * _tabWidth * 0.45) / (_tabWidth + 0.45 * overshoot));
    }
    if (value > maxBound) {
      final overshoot = value - maxBound;
      return maxBound +
          ((overshoot * _tabWidth * 0.45) / (_tabWidth + 0.45 * overshoot));
    }
    return value;
  }

  void _animatePillTo(
    double target, {
    required SpringDescription spring,
    double velocity = 0.0,
  }) {
    final simulation = SpringSimulation(
      spring,
      _pillController.value,
      target,
      velocity,
    );
    _pillController.animateWith(simulation);
  }

  void _onDragStart(DragStartDetails details, double maxLeft) {
    _pillController.stop();
    _isDragging = true;
    final clamped = (details.localPosition.dx - _tabWidth / 2).clamp(
      0.0,
      maxLeft,
    );
    _rawDragLeft = _pillController.value;
    if ((_rawDragLeft - clamped).abs() > _tabWidth * 0.5) {
      _rawDragLeft = clamped;
      _pillController.value = clamped;
    }
    _updateHighlight(_rawDragLeft);
  }

  void _onDragUpdate(DragUpdateDetails details, double maxLeft) {
    _rawDragLeft += details.delta.dx;
    _pillController.value = _rubberBand(_rawDragLeft, maxLeft);
    _updateHighlight(_rawDragLeft.clamp(0.0, maxLeft));
  }

  void _onDragEnd(double velocityPxPerSec, double maxLeft) {
    if (!_isDragging) return;
    _isDragging = false;
    final projected = (_rawDragLeft + velocityPxPerSec * 0.12).clamp(
      0.0,
      maxLeft,
    );
    final targetIndex = (projected / _tabWidth).round().clamp(
      0,
      _items.length - 1,
    );
    final targetLeft = targetIndex * _tabWidth;
    _highlightedIndex.value = targetIndex;

    if (targetIndex != widget.selectedIndex) {
      HapticFeedback.selectionClick();
      widget.onTap(targetIndex);
    }
    _animatePillTo(targetLeft, spring: _dragSpring, velocity: velocityPxPerSec);
  }

  void _updateHighlight(double left) {
    if (_tabWidth <= 0) return;
    final idx = (left / _tabWidth).round().clamp(0, _items.length - 1);
    if (_highlightedIndex.value != idx) {
      _highlightedIndex.value = idx;
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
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
          final newTabWidth = constraints.maxWidth / _items.length;
          if (_tabWidth == 0) {
            _pillController.value = widget.selectedIndex * newTabWidth;
          } else if (_tabWidth != newTabWidth && !_isDragging) {
            _pillController.value = widget.selectedIndex * newTabWidth;
          }
          _tabWidth = newTabWidth;
          final maxLeft = constraints.maxWidth - _tabWidth;

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (d) => _onDragStart(d, maxLeft),
            onHorizontalDragUpdate: (d) => _onDragUpdate(d, maxLeft),
            onHorizontalDragEnd: (d) =>
                _onDragEnd(d.primaryVelocity ?? 0.0, maxLeft),
            onHorizontalDragCancel: () => _onDragEnd(0.0, maxLeft),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _pillController,
                          builder: (context, child) {
                            final raw = _pillController.value;
                            double visualLeft = raw.clamp(0.0, maxLeft);
                            double visualWidth = _tabWidth;
                            if (raw < 0) {
                              final squish = (-raw).clamp(
                                0.0,
                                _tabWidth * 0.24,
                              );
                              visualLeft = 0.0;
                              visualWidth = _tabWidth - squish;
                            } else if (raw > maxLeft) {
                              final squish = (raw - maxLeft).clamp(
                                0.0,
                                _tabWidth * 0.24,
                              );
                              visualWidth = _tabWidth - squish;
                              visualLeft = maxLeft + squish;
                            }

                            return Transform.translate(
                              offset: Offset(visualLeft, 0),
                              child: SizedBox(width: visualWidth, child: child),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      const Color(
                                        0xFF3B82F6,
                                      ).withValues(alpha: 0.18),
                                      const Color(
                                        0xFF6366F1,
                                      ).withValues(alpha: 0.12),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: const Color(
                                      0xFF3B82F6,
                                    ).withValues(alpha: 0.28),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF4F46E5,
                                      ).withValues(alpha: 0.10),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: _highlightedIndex,
                    builder: (context, highlightedIndex, _) {
                      return Row(
                        children: List.generate(_items.length, (index) {
                          final item = _items[index];
                          final isSelected = index == highlightedIndex;

                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (index != widget.selectedIndex) {
                                  HapticFeedback.selectionClick();
                                  widget.onTap(index);
                                }
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedScale(
                                      scale: isSelected ? 1.08 : 1.0,
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      curve: const Cubic(0.23, 1, 0.32, 1),
                                      child: item.assetPath != null
                                          ? Image.asset(
                                              item.assetPath!,
                                              width: Responsive.r(
                                                20,
                                                min: 18,
                                                max: 23,
                                              ),
                                              height: Responsive.r(
                                                20,
                                                min: 18,
                                                max: 23,
                                              ),
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.textSecondary,
                                            )
                                          : Icon(
                                              isSelected
                                                  ? item.activeIcon
                                                  : item.icon,
                                              size: Responsive.r(
                                                20,
                                                min: 18,
                                                max: 23,
                                              ),
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.textSecondary,
                                            ),
                                    ),
                                    const SizedBox(height: 2),
                                    AnimatedDefaultTextStyle(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      curve: const Cubic(0.23, 1, 0.32, 1),
                                      style: TextStyle(
                                        fontSize: Responsive.sp(
                                          11,
                                          min: 10,
                                          max: 12.5,
                                        ),
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.primary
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
                      );
                    },
                  ),
                ],
              ),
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
