import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../detailed_page/detailed_page.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/skeleton_box.dart';
import '../widgets/tactile_scale.dart';
import 'home_model.dart';
import 'home_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final HomeViewModel _viewModel = HomeViewModel();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void refreshLeads() {
    _viewModel.loadLeads(refresh: true);
  }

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
                    const Text(
                      'Filter by Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _viewModel.availableStatuses.map((status) {
                        final selected = _viewModel.statusFilter == status;
                        return ChoiceChip(
                          label: Text(status),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surfaceMuted,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            _viewModel.setStatusFilter(status);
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

  Future<void> _openLeadDetail(LeadItem item) async {
    HapticFeedback.lightImpact();
    await Navigator.of(
      context,
    ).push(CupertinoPageRoute<void>(builder: (_) => DetailedPage(lead: item)));
    refreshLeads();
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.042, min: 14, max: 20);

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final filtered = _viewModel.filteredLeads;

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFEEF0FF), Color(0xFFF7F8FF), Color(0xFFF4F5FF)],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _LeadsHeader(
                  hPad: hPad,
                  leadCount: filtered.length,
                  controller: _searchController,
                  searchQuery: _viewModel.searchQuery,
                  statusFilter: _viewModel.statusFilter,
                  onSearchChanged: _viewModel.setSearchQuery,
                  onClearSearch: () {
                    _searchController.clear();
                    _viewModel.setSearchQuery('');
                  },
                  onOpenFilterSheet: _showFilterSheet,
                  onClearFilter: () {
                    HapticFeedback.selectionClick();
                    _viewModel.setStatusFilter('All');
                  },
                ),
                Expanded(child: _buildBody(filtered, hPad)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(List<LeadItem> filtered, double hPad) {
    if (_viewModel.isLoading && filtered.isEmpty) {
      return _LeadListSkeleton(hPad: hPad);
    }

    if (_viewModel.errorMessage != null && filtered.isEmpty) {
      return _ErrorState(
        message: _viewModel.errorMessage!,
        hPad: hPad,
        onRetry: () => _viewModel.loadLeads(refresh: true),
      );
    }

    if (filtered.isEmpty) {
      return RefreshIndicator.adaptive(
        color: AppColors.primary,
        onRefresh: () => _viewModel.loadLeads(refresh: true),
        child: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          children: [
            SizedBox(height: Responsive.h(0.2, min: 110, max: 180)),
            const _EmptyState(),
          ],
        ),
      );
    }

    final showBottomLoader = _viewModel.isLoadingMore;
    final itemCount = filtered.length + (showBottomLoader ? 1 : 0);

    return RefreshIndicator.adaptive(
      color: AppColors.primary,
      onRefresh: () => _viewModel.loadLeads(refresh: true),
      child: ListView.separated(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          hPad,
          8,
          hPad,
          Responsive.h(0.13, min: 96, max: 124) + Responsive.safeBottom,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= filtered.length) {
            return const _LeadCardSkeleton();
          }
          final item = filtered[index];
          return _PressableLeadCard(
            item: item,
            onTap: () => _openLeadDetail(item),
          );
        },
      ),
    );
  }
}

class _LeadsHeader extends StatelessWidget {
  const _LeadsHeader({
    required this.hPad,
    required this.leadCount,
    required this.controller,
    required this.searchQuery,
    required this.statusFilter,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onOpenFilterSheet,
    required this.onClearFilter,
  });

  final double hPad;
  final int leadCount;
  final TextEditingController controller;
  final String searchQuery;
  final String statusFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onOpenFilterSheet;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) {
    final controlSize = Responsive.w(0.112, min: 42, max: 48);
    final hasFilter = statusFilter != 'All';

    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Solaris',
                      style: TextStyle(
                        fontSize: Responsive.sp(12.5, min: 11.5, max: 14),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6366F1),
                      ),
                    ),
                    Text(
                      'Leads',
                      style: TextStyle(
                        fontSize: Responsive.sp(26, min: 23, max: 29),
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        color: AppColors.textPrimary,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$leadCount ${leadCount == 1 ? 'lead' : 'leads'}',
                      style: TextStyle(
                        fontSize: Responsive.sp(12.5, min: 11.5, max: 14),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: Responsive.r(42, min: 36, max: 48),
                height: Responsive.r(42, min: 36, max: 48),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'S',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: controlSize,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.65),
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    onChanged: onSearchChanged,
                    style: TextStyle(
                      fontSize: Responsive.sp(14.5, min: 13.5, max: 16),
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search leads, phone...',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: Responsive.sp(14, min: 13, max: 15.5),
                      ),
                      prefixIcon: const Icon(
                        CupertinoIcons.search,
                        color: AppColors.textSecondary,
                        size: 19,
                      ),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: onClearSearch,
                              icon: const Icon(
                                CupertinoIcons.xmark_circle_fill,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: (controlSize - 22) / 2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              TactileScale(
                onTap: onOpenFilterSheet,
                pressedScale: 0.92,
                child: Container(
                  width: controlSize,
                  height: controlSize,
                  decoration: BoxDecoration(
                    color: hasFilter
                        ? AppColors.primary
                        : const Color(0xFFE8EAFF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.filter_list_rounded,
                    color: hasFilter ? Colors.white : const Color(0xFF4F46E5),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              switchInCurve: const Cubic(0.23, 1, 0.32, 1),
              switchOutCurve: const Cubic(0.23, 1, 0.32, 1),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(
                    begin: 0.95,
                    end: 1.0,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: hasFilter
                  ? Padding(
                      key: ValueKey(statusFilter),
                      padding: const EdgeInsets.only(top: 10),
                      child: TactileScale(
                        onTap: onClearFilter,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primaryBorder.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Status: $statusFilter',
                                style: TextStyle(
                                  fontSize: Responsive.sp(12, min: 11, max: 13),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                CupertinoIcons.xmark,
                                size: 12,
                                color: AppColors.primaryDark,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty_filter')),
            ),
          ),
        ],
      ),
    );
  }
}

class _PressableLeadCard extends StatelessWidget {
  const _PressableLeadCard({required this.item, required this.onTap});

  final LeadItem item;
  final VoidCallback onTap;

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFEF4444);
      case 'medium':
        return const Color(0xFFD97706);
      case 'low':
        return const Color(0xFF10B981);
      default:
        return AppColors.primary;
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = item.statusColor;
    final priorityText = item.priority.isNotEmpty ? item.priority : 'Normal';
    final priorityColor = _priorityColor(priorityText);
    final subtitle = item.enquiryFor.isNotEmpty
        ? item.enquiryFor
        : item.fullPhone;

    final avatarSize = Responsive.r(42, min: 36, max: 48);
    final chevronSize = Responsive.r(30, min: 26, max: 34);

    return TactileScale(
      onTap: onTap,
      pressedScale: 0.975,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.r(14, min: 11, max: 18),
          vertical: Responsive.r(12, min: 10, max: 15),
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(
            Responsive.r(18, min: 14, max: 22),
          ),
          border: Border.all(color: const Color(0xFFE6E8FA)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withValues(alpha: 0.045),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(
                  Responsive.r(13, min: 10, max: 16),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _initials(item.leadName),
                style: TextStyle(
                  fontSize: Responsive.sp(14.5, min: 13, max: 16.5),
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.leadName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.sp(15.5, min: 14.5, max: 17),
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ColorPill(label: priorityText, color: priorityColor),
                      const SizedBox(width: 5),
                      _ColorPill(label: item.statusName, color: statusColor),
                      if (item.dateAdded.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          item.dateAdded,
                          style: TextStyle(
                            fontSize: Responsive.sp(11.5, min: 10.5, max: 12.5),
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (subtitle.isNotEmpty)
                        Expanded(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: Responsive.sp(
                                12.5,
                                min: 11.5,
                                max: 13.5,
                              ),
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      const SizedBox(width: 8),
                      Container(
                        width: chevronSize,
                        height: chevronSize,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(
                            Responsive.r(10, min: 8, max: 12),
                          ),
                        ),
                        child: Icon(
                          CupertinoIcons.chevron_right,
                          size: Responsive.r(14, min: 12, max: 16),
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorPill extends StatelessWidget {
  const _ColorPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: Responsive.sp(11.5, min: 10.5, max: 12.5),
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(scale: 0.94 + (0.06 * value), child: child),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              CupertinoIcons.tray,
              size: 28,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No leads found',
            style: TextStyle(
              fontSize: Responsive.sp(15.5, min: 14, max: 17),
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.hPad,
    required this.onRetry,
  });

  final String message;
  final double hPad;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: hPad * 1.5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.wifi_exclamationmark,
              size: 40,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: Responsive.sp(14.5, min: 13, max: 16),
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onRetry,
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
}

class _LeadListSkeleton extends StatelessWidget {
  const _LeadListSkeleton({required this.hPad});

  final double hPad;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        hPad,
        8,
        hPad,
        Responsive.h(0.13, min: 96, max: 124),
      ),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const _LeadCardSkeleton(),
    );
  }
}

class _LeadCardSkeleton extends StatelessWidget {
  const _LeadCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E8FA)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SkeletonBox(width: 42, height: 42, borderRadius: 13),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SkeletonBox(
                        width: double.infinity,
                        height: 15,
                        borderRadius: 6,
                      ),
                    ),
                    SizedBox(width: 8),
                    SkeletonBox(width: 52, height: 22, borderRadius: 10),
                    SizedBox(width: 5),
                    SkeletonBox(width: 54, height: 22, borderRadius: 10),
                    SizedBox(width: 8),
                    SkeletonBox(width: 54, height: 11, borderRadius: 5),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SkeletonBox(
                        width: double.infinity,
                        height: 12,
                        borderRadius: 6,
                      ),
                    ),
                    SizedBox(width: 8),
                    SkeletonBox(width: 30, height: 30, borderRadius: 10),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
