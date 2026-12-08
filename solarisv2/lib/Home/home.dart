import 'package:flutter/material.dart';
import '../follow_up/follow_up_page.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/pulsing_loader.dart';
import 'home_model.dart';
import 'home_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeViewModel _viewModel = HomeViewModel();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _viewModel.loadLeads();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 160) {
      _viewModel.loadMore();
    }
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
                  children: _viewModel.availableStatuses.map((status) {
                    final selected = _viewModel.statusFilter == status;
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
                        _viewModel.setStatusFilter(status);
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
    final hPad = Responsive.w(0.04, min: 14, max: 22);
    final controlSize = Responsive.w(0.118, min: 42, max: 50);
    final iconSize = Responsive.w(0.052, min: 18, max: 23);

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final filtered = _viewModel.filteredLeads;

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
                          onChanged: _viewModel.setSearchQuery,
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
                      color: _viewModel.statusFilter == 'All'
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
                            color: _viewModel.statusFilter == 'All'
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
              Expanded(child: _buildBody(filtered, hPad)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(List<LeadItem> filtered, double hPad) {
    if (_viewModel.isLoading && filtered.isEmpty) {
      return const Center(
        child: PulsingLoader(color: AppColors.primary, dotSize: 10),
      );
    }

    if (_viewModel.errorMessage != null && filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad * 1.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                _viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Responsive.sp(14.5, min: 13, max: 16),
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => _viewModel.loadLeads(refresh: true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _viewModel.loadLeads(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: Responsive.h(0.22, min: 120, max: 200)),
            Center(
              child: Text(
                'No leads found',
                style: TextStyle(
                  fontSize: Responsive.sp(15, min: 13.5, max: 16.5),
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final showBottomLoader = _viewModel.isLoadingMore;
    final itemCount = filtered.length + (showBottomLoader ? 1 : 0);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => _viewModel.loadLeads(refresh: true),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: Responsive.h(0.13, min: 96, max: 124)),
        itemCount: itemCount,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          indent: hPad,
          endIndent: hPad,
          color: AppColors.surfaceMuted,
        ),
        itemBuilder: (context, index) {
          if (index >= filtered.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: PulsingLoader(color: AppColors.primary, dotSize: 8),
              ),
            );
          }
          return _LeadRow(item: filtered[index]);
        },
      ),
    );
  }
}

class _LeadRow extends StatelessWidget {
  const _LeadRow({required this.item});

  final LeadItem item;

  @override
  Widget build(BuildContext context) {
    final badgeColor = item.statusColor;
    final badgeBg = badgeColor.withValues(alpha: 0.14);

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
            pageBuilder: (_, _, _) => FollowUpPage(
              leadName: item.leadName,
              phone: item.fullPhone,
              initialStatus: item.statusName,
            ),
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
              backgroundColor: badgeBg,
              child: Icon(Icons.person, color: badgeColor, size: avatarRadius),
            ),
            SizedBox(width: Responsive.w(0.035, min: 12, max: 18)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.leadName,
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
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.statusName,
                          style: TextStyle(
                            fontSize: Responsive.sp(12, min: 11, max: 13),
                            fontWeight: FontWeight.w600,
                            color: badgeColor,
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
                  item.dateAdded,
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
