import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Home/home_model.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/pulsing_loader.dart';
import 'detailed_page_viewmodel.dart';

/// Lead detail and follow-up page opened when tapping a lead card on Home.
class DetailedPage extends StatefulWidget {
  const DetailedPage({super.key, required this.lead});

  final LeadItem lead;

  @override
  State<DetailedPage> createState() => _DetailedPageState();
}

class _DetailedPageState extends State<DetailedPage> {
  late final DetailedPageViewModel _viewModel;
  final TextEditingController _remarkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = DetailedPageViewModel(lead: widget.lead);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _remarkController.dispose();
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

  Future<void> _pickFollowUpDateTime() async {
    final now = DateTime.now();
    final initial = _viewModel.followUpDateTime ?? now;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (pickedTime == null || !mounted) return;

    _viewModel.setFollowUpDateTime(
      DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
    );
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
                            Icons.check_rounded,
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
    if (dt == null) return 'Select date & time';
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day}/${dt.month}/${dt.year} • $hour12:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.045, min: 14, max: 22);
    final sectionGap = Responsive.h(0.016, min: 10, max: 16);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            return Column(
              children: [
                _buildHeader(hPad),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 20),
                    child: Column(
                      children: [
                        _buildLeadInfoCard(),
                        SizedBox(height: sectionGap),
                        _buildFollowUpDateCard(),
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
    );
  }

  Widget _buildHeader(double hPad) {
    final leadCode = _viewModel.lead.leadCode.isNotEmpty
        ? _viewModel.lead.leadCode
        : 'Lead #${_viewModel.lead.id}';

    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 8),
      child: Row(
        children: [
          _CircleIconButton(
            icon: Icons.chevron_left_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add follow-up',
                  style: TextStyle(
                    fontSize: Responsive.sp(18, min: 16, max: 21),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  leadCode,
                  style: TextStyle(
                    fontSize: Responsive.sp(12.5, min: 11, max: 14),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _CircleIconButton(
            icon: Icons.more_vert_rounded,
            onTap: () => _showOptionSheet(
              title: 'Quick Actions',
              options: const ['Change Status', 'Change Priority', 'Assign User'],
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

  Widget _buildLeadInfoCard() {
    final lead = _viewModel.lead;
    final phone = lead.fullPhone.trim().isNotEmpty ? lead.fullPhone : '—';
    final enquiry = lead.enquiryFor.trim().isNotEmpty ? lead.enquiryFor : '—';

    return _SectionSurface(
      child: Column(
        children: [
          _DetailInfoRow(
            icon: Icons.person_rounded,
            label: 'Lead Name',
            value: lead.leadName.isNotEmpty ? lead.leadName : 'Unnamed Lead',
          ),
          const _CardDivider(),
          _DetailInfoRow(
            icon: Icons.phone_rounded,
            label: 'Phone No',
            value: phone,
            trailing: Material(
              color: AppColors.primarySoft,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _copyPhone,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    Icons.call_rounded,
                    size: Responsive.w(0.048, min: 18, max: 22),
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
          const _CardDivider(),
          _DetailInfoRow(
            icon: Icons.article_outlined,
            label: 'Enquiry For',
            value: enquiry,
          ),
          const _CardDivider(),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _showOptionSheet(
                      title: 'Select Status',
                      options: DetailedPageViewModel.statusOptions,
                      current: _viewModel.status,
                      onSelected: _viewModel.setStatus,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _viewModel.statusColor.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _viewModel.statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _viewModel.status,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      13,
                                      min: 11.5,
                                      max: 14.5,
                                    ),
                                    fontWeight: FontWeight.w600,
                                    color: _viewModel.statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, color: AppColors.border),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Follow Up',
                          style: TextStyle(
                            fontSize: Responsive.sp(13, min: 12, max: 14.5),
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Switch(
                          value: _viewModel.followUpEnabled,
                          onChanged: _viewModel.setFollowUpEnabled,
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppColors.primary,
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: AppColors.border,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _CardDivider(),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _SplitMetaCell(
                    icon: Icons.flag_rounded,
                    iconColor: _viewModel.priorityColor,
                    label: 'Priority',
                    value: _viewModel.priority,
                    onTap: () => _showOptionSheet(
                      title: 'Select Priority',
                      options: DetailedPageViewModel.priorityOptions,
                      current: _viewModel.priority,
                      onSelected: _viewModel.setPriority,
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, color: AppColors.border),
                Expanded(
                  child: _SplitMetaCell(
                    icon: Icons.people_outline_rounded,
                    iconColor: AppColors.textSecondary,
                    label: 'Assigned To',
                    value: _viewModel.assignedTo,
                    onTap: () => _showOptionSheet(
                      title: 'Assign To',
                      options: DetailedPageViewModel.assignedToOptions,
                      current: _viewModel.assignedTo,
                      onSelected: _viewModel.setAssignedTo,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowUpDateCard() {
    final enabled = _viewModel.followUpEnabled;
    final dateText = enabled
        ? _formatFollowUpDate(_viewModel.followUpDateTime)
        : 'Follow-up disabled';

    return _SectionSurface(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: enabled ? _pickFollowUpDateTime : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: Responsive.w(0.05, min: 18, max: 22),
                color: enabled ? AppColors.textSecondary : AppColors.textMuted,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Follow Up Date',
                      style: TextStyle(
                        fontSize: Responsive.sp(12, min: 11, max: 13.5),
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      dateText,
                      style: TextStyle(
                        fontSize: Responsive.sp(14.5, min: 13, max: 16),
                        fontWeight: FontWeight.w700,
                        color: enabled
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: enabled ? AppColors.textSecondary : AppColors.textMuted,
                size: Responsive.w(0.056, min: 20, max: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRemarkCard() {
    return _SectionSurface(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: Responsive.w(0.048, min: 18, max: 22),
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Text(
                  'Remark',
                  style: TextStyle(
                    fontSize: Responsive.sp(13, min: 12, max: 14.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _remarkController,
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
                  fontStyle: FontStyle.italic,
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: AppColors.surfaceMuted,
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveBar(double hPad) {
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
      child: SizedBox(
        width: double.infinity,
        height: Responsive.h(0.062, min: 48, max: 56),
        child: FilledButton.icon(
          onPressed: _viewModel.isSaving ? null : _save,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: const StadiumBorder(),
            elevation: 0,
          ),
          icon: _viewModel.isSaving
              ? const SizedBox.shrink()
              : const Icon(Icons.save_outlined, color: Colors.white, size: 20),
          label: _viewModel.isSaving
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
    return Container(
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
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Icon(icon, color: AppColors.textPrimary, size: 22),
        ),
      ),
    );
  }
}

class _SectionSurface extends StatelessWidget {
  const _SectionSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, thickness: 1, color: AppColors.border);
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(
            icon,
            size: Responsive.w(0.05, min: 18, max: 22),
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: Responsive.sp(12, min: 11, max: 13.5),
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
          if (trailing != null) ...[
            const SizedBox(width: 10),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _SplitMetaCell extends StatelessWidget {
  const _SplitMetaCell({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: Responsive.w(0.048, min: 18, max: 22),
              color: iconColor,
            ),
            const SizedBox(width: 10),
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
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.sp(14, min: 12.5, max: 15.5),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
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
