import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Home/home_model.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/calendar_dropdown.dart';
import '../widgets/pulsing_loader.dart';
import '../widgets/tactile_scale.dart';
import 'detailed_page_viewmodel.dart';

/// Lead / customer detail and follow-up page opened from Home.
class DetailedPage extends StatefulWidget {
  const DetailedPage({super.key, required this.lead});

  final LeadItem lead;

  @override
  State<DetailedPage> createState() => _DetailedPageState();
}

class _DetailedPageState extends State<DetailedPage> {
  late final DetailedPageViewModel _viewModel;
  final TextEditingController _remarkController = TextEditingController();
  final FocusNode _remarkFocusNode = FocusNode();
  bool _infoExpanded = true;
  bool _isCalendarOpen = false;

  @override
  void initState() {
    super.initState();
    _viewModel = DetailedPageViewModel(lead: widget.lead);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _remarkController.dispose();
    _remarkFocusNode.dispose();
    super.dispose();
  }

  Future<void> _copyPhone() async {
    final phone = _viewModel.lead.fullPhone.trim();
    if (phone.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $phone'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickFollowUpDateTime({BuildContext? anchorContext}) async {
    final now = DateTime.now();
    final initial = _viewModel.followUpDateTime ?? now;

    final pickedDate = await showCalendarDropdown(
      context: context,
      anchorContext: anchorContext,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null || !mounted) return;

    _viewModel.setFollowUpDateTime(pickedDate);
  }

  Future<void> _showOptionSheet({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.surfaceMuted),
                ...options.map((option) {
                  final selected = option == current;
                  return ListTile(
                    title: Text(
                      option,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(
                            CupertinoIcons.checkmark_alt,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      onSelected(option);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    if (_viewModel.isSaving) return;
    await _viewModel.saveFollowUp(remark: _remarkController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Follow-up saved'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  String _formatFollowUpDate(DateTime? dt) {
    if (dt == null) return 'Select date';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.042, min: 14, max: 20);
    final sectionGap = Responsive.h(0.016, min: 12, max: 16);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FF),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEEF0FF), Color(0xFFF7F8FF), Color(0xFFF4F5FF)],
          ),
        ),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              return Column(
                children: [
                  _buildTopBar(hPad),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 20),
                      child: Column(
                        children: [
                          _buildHeroCard(),
                          SizedBox(height: sectionGap),
                          _buildLeadInformationCard(),
                          SizedBox(height: sectionGap),
                          _buildFollowUpCard(),
                          SizedBox(height: sectionGap),
                          _buildRemarkCard(),
                        ],
                      ),
                    ),
                  ),
                  _buildSaveBar(hPad),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(double hPad) {
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CircleIconButton(
            icon: CupertinoIcons.back,
            onTap: () => Navigator.of(context).pop(),
          ),
          _CircleIconButton(
            icon: Icons.more_vert_rounded,
            onTap: () => _showOptionSheet(
              title: 'Quick Actions',
              options: const [
                'Change Status',
                'Change Priority',
                'Assign User',
              ],
              current: '',
              onSelected: (action) {
                if (action == 'Change Status') {
                  _showOptionSheet(
                    title: 'Select Status',
                    options: DetailedPageViewModel.statusOptions,
                    current: _viewModel.status,
                    onSelected: _viewModel.setStatus,
                  );
                } else if (action == 'Change Priority') {
                  _showOptionSheet(
                    title: 'Select Priority',
                    options: DetailedPageViewModel.priorityOptions,
                    current: _viewModel.priority,
                    onSelected: _viewModel.setPriority,
                  );
                } else {
                  _showOptionSheet(
                    title: 'Assign To',
                    options: DetailedPageViewModel.assignedToOptions,
                    current: _viewModel.assignedTo,
                    onSelected: _viewModel.setAssignedTo,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    final name = _viewModel.lead.leadName.isNotEmpty
        ? _viewModel.lead.leadName
        : 'Unnamed Lead';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF9F8FF), Color(0xFFFFFFFF)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6E8FA)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: Responsive.sp(20, min: 18, max: 23),
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              TactileScale(
                onTap: () => _showOptionSheet(
                  title: 'Select Status',
                  options: DetailedPageViewModel.statusOptions,
                  current: _viewModel.status,
                  onSelected: _viewModel.setStatus,
                ),
                enableHaptic: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primaryBorder.withValues(alpha: 0.75),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _viewModel.statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _viewModel.status,
                        style: TextStyle(
                          fontSize: Responsive.sp(12.5, min: 11.5, max: 14),
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        CupertinoIcons.chevron_down,
                        size: 13,
                        color: AppColors.primaryDark,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _QuickActionTile(
                icon: CupertinoIcons.phone,
                label: 'Call',
                color: const Color(0xFF0D9488),
                onTap: _copyPhone,
              ),
              const SizedBox(width: 8),
              _QuickActionTile(
                icon: CupertinoIcons.pencil,
                label: 'Edit',
                color: const Color(0xFF6366F1),
                onTap: () => _showOptionSheet(
                  title: 'Select Priority',
                  options: DetailedPageViewModel.priorityOptions,
                  current: _viewModel.priority,
                  onSelected: _viewModel.setPriority,
                ),
              ),
              const SizedBox(width: 8),
              _QuickActionTile(
                icon: CupertinoIcons.calendar,
                label: 'Follow-up',
                color: const Color(0xFFD97706),
                onTap: () {
                  if (!_viewModel.followUpEnabled) {
                    _viewModel.setFollowUpEnabled(true);
                  }
                  _pickFollowUpDateTime();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeadInformationCard() {
    final lead = _viewModel.lead;
    final phone = lead.fullPhone.trim().isNotEmpty ? lead.fullPhone : '—';
    final enquiry = lead.enquiryFor.trim().isNotEmpty ? lead.enquiryFor : '—';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _infoExpanded = !_infoExpanded);
            },
            borderRadius: BorderRadius.circular(10),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    CupertinoIcons.person,
                    size: 16,
                    color: Color(0xFF4F46E5),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Lead information',
                    style: TextStyle(
                      fontSize: Responsive.sp(15.5, min: 14.5, max: 17.5),
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.25,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  _infoExpanded ? 'Hide' : 'Show',
                  style: TextStyle(
                    fontSize: Responsive.sp(12.5, min: 11.5, max: 14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StackedInfoBox(
                    label: 'Lead name',
                    value: lead.leadName.isNotEmpty
                        ? lead.leadName
                        : 'Unnamed Lead',
                  ),
                  const SizedBox(height: 10),
                  _StackedInfoBox(
                    label: 'Phone no',
                    value: phone,
                    trailing: TactileScale(
                      onTap: _copyPhone,
                      enableHaptic: true,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF0D9488,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          CupertinoIcons.phone,
                          size: 17,
                          color: Color(0xFF0D9488),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _StackedInfoBox(label: 'Enquiry for', value: enquiry),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TactileScale(
                          onTap: () => _showOptionSheet(
                            title: 'Select Priority',
                            options: DetailedPageViewModel.priorityOptions,
                            current: _viewModel.priority,
                            onSelected: _viewModel.setPriority,
                          ),
                          enableHaptic: true,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: _viewModel.priorityColor.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Priority',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      11.5,
                                      min: 10.5,
                                      max: 13,
                                    ),
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _viewModel.priority,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      14,
                                      min: 13,
                                      max: 15.5,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF92400E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TactileScale(
                          onTap: () => _showOptionSheet(
                            title: 'Assign To',
                            options: DetailedPageViewModel.assignedToOptions,
                            current: _viewModel.assignedTo,
                            onSelected: _viewModel.setAssignedTo,
                          ),
                          enableHaptic: true,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted.withValues(
                                alpha: 0.65,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.border.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Assigned to',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      11.5,
                                      min: 10.5,
                                      max: 13,
                                    ),
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _viewModel.assignedTo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      14,
                                      min: 13,
                                      max: 15.5,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: _infoExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeOutCubic,
          ),
        ],
      ),
    );
  }

  Widget _buildFollowUpCard() {
    final enabled = _viewModel.followUpEnabled;
    final dateText = enabled
        ? _formatFollowUpDate(_viewModel.followUpDateTime)
        : 'Follow-up disabled';
    const amber = Color(0xFFD97706);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFDE6D2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  CupertinoIcons.calendar,
                  size: 16,
                  color: amber,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Follow up',
                  style: TextStyle(
                    fontSize: Responsive.sp(15.5, min: 14.5, max: 17.5),
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              CupertinoSwitch(
                value: enabled,
                activeTrackColor: AppColors.primary,
                onChanged: (value) {
                  HapticFeedback.selectionClick();
                  _viewModel.setFollowUpEnabled(value);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          TactileScale(
            onTap: enabled
                ? () => setState(() => _isCalendarOpen = !_isCalendarOpen)
                : null,
            enableHaptic: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isCalendarOpen
                      ? AppColors.primary
                      : AppColors.border.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Follow up date',
                          style: TextStyle(
                            fontSize: Responsive.sp(11.5, min: 10.5, max: 13),
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          dateText,
                          style: TextStyle(
                            fontSize: Responsive.sp(14, min: 13, max: 15.5),
                            fontWeight: FontWeight.w600,
                            color: enabled
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (enabled)
                    Icon(
                      _isCalendarOpen
                          ? CupertinoIcons.chevron_up
                          : CupertinoIcons.chevron_down,
                      size: 15,
                      color: _isCalendarOpen
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                ],
              ),
            ),
          ),
          InlineCalendarDropdown(
            expanded: enabled && _isCalendarOpen,
            initialDate: _viewModel.followUpDateTime,
            firstDate: DateTime(DateTime.now().year - 1),
            lastDate: DateTime(DateTime.now().year + 5),
            onDateSelected: (picked) {
              setState(() => _isCalendarOpen = false);
              _viewModel.setFollowUpDateTime(picked);
            },
            onCancel: () => setState(() => _isCalendarOpen = false),
          ),
        ],
      ),
    );
  }

  Widget _buildRemarkCard() {
    const mint = Color(0xFF0D9488);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2FBF8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD1F2E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: mint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  CupertinoIcons.chat_bubble_text,
                  size: 16,
                  color: mint,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Remark',
                style: TextStyle(
                  fontSize: Responsive.sp(15.5, min: 14.5, max: 17.5),
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _remarkController,
            focusNode: _remarkFocusNode,
            minLines: 4,
            maxLines: 6,
            textInputAction: TextInputAction.newline,
            style: TextStyle(
              fontSize: Responsive.sp(14, min: 13, max: 15.5),
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Add your remark here...',
              hintStyle: TextStyle(
                fontSize: Responsive.sp(13.5, min: 12, max: 15),
                color: AppColors.textMuted,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.6),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveBar(double hPad) {
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
      child: TactileScale(
        onTap: _viewModel.isSaving ? null : _save,
        enableHaptic: true,
        child: Container(
          width: double.infinity,
          height: Responsive.h(0.062, min: 48, max: 56),
          decoration: BoxDecoration(
            gradient: _viewModel.isSaving
                ? null
                : const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
                  ),
            color: _viewModel.isSaving
                ? AppColors.primary.withValues(alpha: 0.7)
                : null,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4F46E5).withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: _viewModel.isSaving
              ? const PulsingLoader(dotSize: 7, spacing: 5)
              : Text(
                  'Save',
                  style: TextStyle(
                    fontSize: Responsive.sp(15.5, min: 14, max: 17),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = Responsive.w(0.105, min: 38, max: 44);
    return TactileScale(
      onTap: onTap,
      enableHaptic: true,
      pressedScale: 0.92,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 20),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TactileScale(
        onTap: onTap,
        enableHaptic: true,
        pressedScale: 0.94,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: Responsive.sp(11.5, min: 10.5, max: 12.5),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StackedInfoBox extends StatelessWidget {
  const _StackedInfoBox({
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: Responsive.sp(11.5, min: 10.5, max: 13),
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: Responsive.sp(14.5, min: 13, max: 16),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}
