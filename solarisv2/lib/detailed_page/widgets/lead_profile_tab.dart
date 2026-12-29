import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/calendar_dropdown.dart';
import '../../widgets/pulsing_loader.dart';
import '../detailed_page_viewmodel.dart';

/// Profile tab preserving lead details, priority, assignee, follow-up, and remarks.
class LeadProfileTab extends StatelessWidget {
  const LeadProfileTab({
    super.key,
    required this.viewModel,
    required this.remarkController,
    required this.isCalendarOpen,
    required this.onToggleCalendar,
    required this.onCopyPhone,
    required this.onPickPriority,
    required this.onPickAssignee,
    required this.onPickStatus,
    required this.onSave,
  });

  final DetailedPageViewModel viewModel;
  final TextEditingController remarkController;
  final bool isCalendarOpen;
  final VoidCallback onToggleCalendar;
  final VoidCallback onCopyPhone;
  final VoidCallback onPickPriority;
  final VoidCallback onPickAssignee;
  final VoidCallback onPickStatus;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final lead = viewModel.lead;
    final phone = lead.fullPhone.trim().isNotEmpty ? lead.fullPhone : '—';
    final enquiry = lead.enquiryFor.trim().isNotEmpty ? lead.enquiryFor : '—';
    final enabled = viewModel.followUpEnabled;
    final followUpText = enabled
        ? formatDateDmy(viewModel.followUpDateTime, fallback: 'Select date')
        : 'Follow-up disabled';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionCard(
          icon: CupertinoIcons.person,
          iconColor: const Color(0xFF4F46E5),
          title: 'Lead information',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoTile(label: 'Lead name', value: viewModel.displayName),
              const SizedBox(height: 10),
              _InfoTile(
                label: 'Phone no',
                value: phone,
                trailing: IconButton(
                  onPressed: onCopyPhone,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(
                      0xFF0D9488,
                    ).withValues(alpha: 0.12),
                  ),
                  icon: const Icon(
                    CupertinoIcons.phone,
                    size: 17,
                    color: Color(0xFF0D9488),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _InfoTile(label: 'Enquiry for', value: enquiry),
              const SizedBox(height: 10),
              _SelectableTile(
                label: 'Status',
                value: viewModel.status,
                backgroundColor: AppColors.primarySoft,
                valueColor: AppColors.primaryDark,
                onTap: onPickStatus,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _SelectableTile(
                      label: 'Priority',
                      value: viewModel.priority,
                      backgroundColor: viewModel.priorityColor.withValues(
                        alpha: 0.12,
                      ),
                      valueColor: const Color(0xFF92400E),
                      onTap: onPickPriority,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SelectableTile(
                      label: 'Assigned to',
                      value: viewModel.assignedTo,
                      backgroundColor: AppColors.surfaceMuted.withValues(
                        alpha: 0.7,
                      ),
                      valueColor: AppColors.textPrimary,
                      onTap: onPickAssignee,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8F1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFDE6D2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD97706).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      CupertinoIcons.calendar,
                      size: 16,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Follow up',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  CupertinoSwitch(
                    value: enabled,
                    activeTrackColor: AppColors.primary,
                    onChanged: viewModel.setFollowUpEnabled,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _SelectableTile(
                label: 'Follow up date',
                value: followUpText,
                backgroundColor: AppColors.surface,
                valueColor: enabled
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                onTap: enabled ? onToggleCalendar : null,
                trailingIcon: enabled
                    ? (isCalendarOpen
                          ? CupertinoIcons.chevron_up
                          : CupertinoIcons.chevron_down)
                    : null,
              ),
              InlineCalendarDropdown(
                expanded: enabled && isCalendarOpen,
                initialDate: viewModel.followUpDateTime,
                firstDate: DateTime(DateTime.now().year - 1),
                lastDate: DateTime(DateTime.now().year + 5),
                onDateSelected: (picked) {
                  viewModel.setFollowUpDateTime(picked);
                  onToggleCalendar();
                },
                onCancel: onToggleCalendar,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF2FBF8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFD1F2E8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D9488).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      CupertinoIcons.chat_bubble_text,
                      size: 16,
                      color: Color(0xFF0D9488),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Remark',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: remarkController,
                minLines: 3,
                maxLines: 5,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Add your remark here...',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFDCE3EC)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: Responsive.r(48, min: 46, max: 52),
          child: FilledButton(
            onPressed: viewModel.isSaving ? null : onSave,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: viewModel.isSaving
                ? const PulsingLoader(dotSize: 7, spacing: 5)
                : const Text(
                    'Save changes',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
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
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _SelectableTile extends StatelessWidget {
  const _SelectableTile({
    required this.label,
    required this.value,
    required this.backgroundColor,
    required this.valueColor,
    this.onTap,
    this.trailingIcon = CupertinoIcons.chevron_down,
  });

  final String label;
  final String value;
  final Color backgroundColor;
  final Color valueColor;
  final VoidCallback? onTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);

    return Material(
      color: backgroundColor,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: valueColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingIcon != null)
                Icon(trailingIcon, size: 14, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
