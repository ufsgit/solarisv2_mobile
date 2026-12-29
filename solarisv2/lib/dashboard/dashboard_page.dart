import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/solaris_app_bar.dart';
import 'dashboard_model.dart';
import 'dashboard_viewmodel.dart';
import 'widgets/dashboard_stat_card.dart';
import 'widgets/dashboard_tab_bar.dart';

/// Main dashboard overview displaying header, filter tabs, and KPI stat cards.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DashboardViewModel _viewModel = DashboardViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              color: AppColors.surface.withValues(alpha: 0.94),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Dashboard',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (_viewModel.hasActiveFilter)
                          TextButton(
                            onPressed: () {
                              _viewModel.resetFilters();
                              Navigator.pop(sheetContext);
                            },
                            child: const Text('Reset'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _viewModel.dateFilters.map((filter) {
                        final isSelected = _viewModel.dateFilter == filter;
                        return ChoiceChip(
                          label: Text(filter.label),
                          selected: isSelected,
                          showCheckmark: false,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surfaceMuted,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            _viewModel.selectDateFilter(filter);
                            Navigator.pop(sheetContext);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _onStatCardTap(DashboardStatCardModel item, int totalCount) {
    final percentage = item.percentageOf(totalCount);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('${item.title}: ${item.count} ($percentage% of total)'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.048, min: 16, max: 24);
    final headerHPad = Responsive.w(0.028, min: 10, max: 14);
    final gridSpacing = Responsive.w(0.038, min: 12, max: 18);
    // Reserve space below the grid for AppShell's floating bottom bar and FAB.
    final bottomInset =
        Responsive.h(0.016, min: 10, max: 18) +
        Responsive.r(108, min: 96, max: 120);

    return Container(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SolarisAppBar(
              title: 'Dashboard',
              horizontalPadding: headerHPad,
            ),
            Expanded(
              child: ColoredBox(
                color: AppColors.background,
                child: ListenableBuilder(
                  listenable: _viewModel,
                  builder: (context, _) {
                    final stats = _viewModel.stats;
                    final totalCount = _viewModel.totalCount;

                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _viewModel.refresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(
                          hPad,
                          Responsive.h(0.018, min: 12, max: 18),
                          hPad,
                          bottomInset,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DashboardTabBar(
                              tabs: _viewModel.tabs,
                              selectedTab: _viewModel.selectedTab,
                              onTabSelected: _viewModel.selectTab,
                              onFilterTap: _showFilterSheet,
                              hasActiveFilter: _viewModel.hasActiveFilter,
                            ),
                            SizedBox(
                              height: Responsive.h(0.024, min: 16, max: 24),
                            ),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: stats.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: gridSpacing,
                                    mainAxisSpacing: gridSpacing,
                                    childAspectRatio: 0.80,
                                  ),
                              itemBuilder: (context, index) {
                                final item = stats[index];
                                return DashboardStatCard(
                                  key: ValueKey(
                                    '${_viewModel.selectedTab.name}_${item.id}',
                                  ),
                                  item: item,
                                  totalCount: totalCount,
                                  onTap: () => _onStatCardTap(item, totalCount),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
