import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../detailed_page/detailed_page.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/pulsing_loader.dart';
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
              color: AppColors.surface.withValues(alpha: 0.92),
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
    await Navigator.of(context).push(
      CupertinoPageRoute<void>(builder: (_) => DetailedPage(lead: item)),
    );
    refreshLeads();
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.042, min: 14, max: 22);

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final filtered = _viewModel.filteredLeads;

        return ColoredBox(
          color: AppColors.background,
          child: Column(
            children: [
              _FloatingSearchHeader(
                hPad: hPad,
                controller: _searchController,
                searchQuery: _viewModel.searchQuery,
                statusFilter: _viewModel.statusFilter,
                onSearchChanged: _viewModel.setSearchQuery,
                onClearSearch: () {
                  _searchController.clear();
                  _viewModel.setSearchQuery('');
                },
                onOpenFilterSheet: _showFilterSheet,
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
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          hPad,
          Responsive.h(0.014, min: 10, max: 16),
          hPad,
          Responsive.h(0.13, min: 96, max: 124),
        ),
        itemCount: itemCount,
        separatorBuilder: (_, _) =>
            SizedBox(height: Responsive.h(0.014, min: 10, max: 14)),
        itemBuilder: (context, index) {
          if (index >= filtered.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: PulsingLoader(color: AppColors.primary, dotSize: 8),
              ),
            );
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

class _FloatingSearchHeader extends StatelessWidget {
  const _FloatingSearchHeader({
    required this.hPad,
    required this.controller,
    required this.searchQuery,
    required this.statusFilter,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onOpenFilterSheet,
  });

  final double hPad;
  final TextEditingController controller;
  final String searchQuery;
  final String statusFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onOpenFilterSheet;

  @override
  Widget build(BuildContext context) {
    final controlSize = Responsive.w(0.112, min: 40, max: 48);
    final iconSize = Responsive.w(0.048, min: 18, max: 22);
    final hasFilter = statusFilter != 'All';

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.85),
            border: Border(
              bottom: BorderSide(
                color: AppColors.border.withValues(alpha: 0.5),
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  hPad,
                  Responsive.h(0.014, min: 10, max: 16),
                  hPad,
                  Responsive.h(0.01, min: 8, max: 12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: controlSize,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TextField(
                          controller: controller,
                          onChanged: onSearchChanged,
                          style: TextStyle(
                            fontSize: Responsive.sp(15, min: 13.5, max: 16.5),
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search leads, phone...',
                            hintStyle: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: Responsive.sp(14.5, min: 13, max: 16),
                            ),
                            prefixIcon: Icon(
                              CupertinoIcons.search,
                              color: AppColors.textSecondary,
                              size: iconSize,
                            ),
                            suffixIcon: searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: onClearSearch,
                                    icon: Icon(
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
                    SizedBox(width: Responsive.w(0.025, min: 8, max: 12)),
                    Material(
                      color: hasFilter
                          ? AppColors.primary
                          : AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: onOpenFilterSheet,
                        child: SizedBox(
                          width: controlSize,
                          height: controlSize,
                          child: Icon(
                            CupertinoIcons.slider_horizontal_3,
                            color: hasFilter ? Colors.white : AppColors.primary,
                            size: iconSize,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PressableLeadCard extends StatefulWidget {
  const _PressableLeadCard({required this.item, required this.onTap});

  final LeadItem item;
  final VoidCallback onTap;

  @override
  State<_PressableLeadCard> createState() => _PressableLeadCardState();
}

class _PressableLeadCardState extends State<_PressableLeadCard> {
  bool _pressed = false;

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFEF4444);
      case 'medium':
        return const Color(0xFFF59E0B);
      case 'low':
        return const Color(0xFF10B981);
      default:
        return AppColors.textSecondary;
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
    final item = widget.item;
    final statusColor = item.statusColor;
    final priorityText = item.priority.isNotEmpty ? item.priority : 'Normal';
    final priorityColor = _priorityColor(priorityText);
    final hPad = Responsive.w(0.04, min: 14, max: 18);
    final vPad = Responsive.h(0.016, min: 12, max: 16);
    final avatarSize = Responsive.w(0.118, min: 42, max: 50);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: Duration(milliseconds: _pressed ? 90 : 220),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: statusColor.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: statusColor.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
            child: Row(
              children: [
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        statusColor.withValues(alpha: 0.18),
                        statusColor.withValues(alpha: 0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.25),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _initials(item.leadName),
                    style: TextStyle(
                      fontSize: Responsive.sp(15, min: 13.5, max: 17),
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                SizedBox(width: Responsive.w(0.034, min: 12, max: 16)),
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
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.enquiryFor.isNotEmpty
                            ? item.enquiryFor
                            : item.fullPhone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(13, min: 11.5, max: 14),
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _ColorPill(
                            label: priorityText,
                            color: priorityColor,
                            icon: CupertinoIcons.flag_fill,
                          ),
                          _ColorPill(
                            label: item.statusName,
                            color: statusColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.dateAdded,
                      style: TextStyle(
                        fontSize: Responsive.sp(11.5, min: 10.5, max: 12.5),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: Responsive.w(0.076, min: 28, max: 32),
                      height: Responsive.w(0.076, min: 28, max: 32),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CupertinoIcons.chevron_right,
                        size: Responsive.w(0.038, min: 14, max: 16),
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorPill extends StatelessWidget {
  const _ColorPill({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 4),
          ] else ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: Responsive.sp(11.5, min: 10.5, max: 12.5),
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Column(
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
