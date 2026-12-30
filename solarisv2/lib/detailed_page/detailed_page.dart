import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../home/home_model.dart';
import '../task/create_task_page.dart';
import '../task/task_detail_page.dart';
import '../task/task_model.dart';
import '../task/task_viewmodel.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/tactile_scale.dart';
import 'detailed_page_model.dart';
import 'detailed_page_viewmodel.dart';
import 'widgets/lead_chat_tab.dart';
import 'widgets/lead_detail_header.dart';
import 'widgets/lead_documents_tab.dart';
import 'widgets/lead_profile_tab.dart';
import 'widgets/lead_tasks_tab.dart';
import 'widgets/lead_timeline_tab.dart';

/// Lead detail page with action bar, 5-tab navigation, and document uploads.
class DetailedPage extends StatefulWidget {
  const DetailedPage({
    super.key,
    required this.lead,
    this.initialTab = LeadDetailTab.profile,
  });

  final LeadItem lead;
  final LeadDetailTab initialTab;

  @override
  State<DetailedPage> createState() => _DetailedPageState();
}

class _DetailedPageState extends State<DetailedPage> {
  late final DetailedPageViewModel _viewModel;
  final TaskViewModel _taskViewModel = TaskViewModel();
  final TextEditingController _documentNameController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  final TextEditingController _chatController = TextEditingController();
  bool _isCalendarOpen = false;

  @override
  void initState() {
    super.initState();
    _viewModel = DetailedPageViewModel(
      lead: widget.lead,
      initialTab: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _taskViewModel.dispose();
    _documentNameController.dispose();
    _remarkController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _copyPhone() async {
    final phone = _viewModel.lead.fullPhone.trim();
    if (phone.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: phone));
    _showMessage('Copied $phone');
  }

  Future<void> _handleUploadDocument() async {
    FocusScope.of(context).unfocus();
    final err = await _viewModel.uploadDocument(
      customName: _documentNameController.text,
    );
    if (!mounted) return;
    if (err == null) {
      _documentNameController.clear();
      _showMessage('Document uploaded');
    } else {
      _showMessage(err);
    }
  }

  Future<void> _confirmDeleteLead() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete lead?'),
        content: Text('Delete "${_viewModel.displayName}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final err = await _viewModel.deleteLead();
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pop();
    } else {
      _showMessage(err);
    }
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

  Future<void> _saveProfile() async {
    if (_viewModel.isSaving) return;
    await _viewModel.saveFollowUp(remark: _remarkController.text);
    _remarkController.clear();
    _showMessage('Follow-up saved');
  }

  Future<void> _openTask(TaskItem task) async {
    final result = await Navigator.of(context).push<String>(
      CupertinoPageRoute<String>(
        builder: (_) => TaskDetailPage(
          task: task,
          taskViewModel: _taskViewModel,
        ),
      ),
    );
    if (result != null) {
      _showMessage(result);
      await _viewModel.loadLeadTasks(force: true);
    }
  }

  Future<void> _openCreateTask() async {
    HapticFeedback.selectionClick();
    final result = await Navigator.of(context).push<String>(
      PageRouteBuilder<String>(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, _, _) => CreateTaskPage(
          taskViewModel: _taskViewModel,
          leadId: _viewModel.lead.id > 0 ? _viewModel.lead.id : null,
          leadName: _viewModel.displayName,
        ),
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
    if (result != null && mounted) {
      _showMessage(result);
      await _viewModel.loadLeadTasks(force: true);
    }
  }

  void _sendChat() {
    final text = _chatController.text;
    if (text.trim().isEmpty) return;
    _viewModel.sendChatMessage(text);
    _chatController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.042, min: 14, max: 20);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      floatingActionButton: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.activeTab != LeadDetailTab.tasks) {
            return const SizedBox.shrink();
          }
          final size = Responsive.r(56, min: 48, max: 62);
          return TactileScale(
            onTap: _openCreateTask,
            enableHaptic: true,
            pressedScale: 0.92,
            borderRadius: BorderRadius.circular(size),
            child: Container(
              width: size,
              height: size,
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
          );
        },
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            return Column(
              children: [
                LeadDetailHeader(
                  avatarInitial: _viewModel.avatarInitial,
                  leadName: _viewModel.displayName,
                  badgeLabel: _viewModel.badgeLabel,
                  phone: _viewModel.lead.fullPhone.trim(),
                  activeTab: _viewModel.activeTab,
                  taskCount: _viewModel.taskCount,
                  isDeleting: _viewModel.isDeleting,
                  onTabSelected: (tab) {
                    HapticFeedback.selectionClick();
                    _viewModel.selectTab(tab);
                  },
                  onPhoneTap: _copyPhone,
                  onEditTap: () {
                    HapticFeedback.selectionClick();
                    _viewModel.selectTab(LeadDetailTab.profile);
                  },
                  onDeleteTap: _confirmDeleteLead,
                  onCancelTap: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      hPad,
                      14,
                      hPad,
                      _viewModel.activeTab == LeadDetailTab.tasks ? 92 : 24,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            ...previousChildren,
                            ?currentChild,
                          ],
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(_viewModel.activeTab),
                        child: _buildActiveTab(),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildActiveTab() {
    switch (_viewModel.activeTab) {
      case LeadDetailTab.profile:
        return LeadProfileTab(
          viewModel: _viewModel,
          remarkController: _remarkController,
          isCalendarOpen: _isCalendarOpen,
          onToggleCalendar: () =>
              setState(() => _isCalendarOpen = !_isCalendarOpen),
          onCopyPhone: _copyPhone,
          onPickStatus: () => _showOptionSheet(
            title: 'Select Status',
            options: _viewModel.statusOptions,
            current: _viewModel.status,
            onSelected: _viewModel.setStatus,
          ),
          onPickPriority: () => _showOptionSheet(
            title: 'Select Priority',
            options: _viewModel.priorityOptions,
            current: _viewModel.priority,
            onSelected: _viewModel.setPriority,
          ),
          onPickAssignee: () => _showOptionSheet(
            title: 'Assign To',
            options: _viewModel.assignedToOptions,
            current: _viewModel.assignedTo,
            onSelected: _viewModel.setAssignedTo,
          ),
          onSave: _saveProfile,
        );
      case LeadDetailTab.timeline:
        return LeadTimelineTab(events: _viewModel.timelineEvents);
      case LeadDetailTab.documents:
        return LeadDocumentsTab(
          leadName: _viewModel.displayName,
          documentTypes: _viewModel.documentTypes,
          selectedDocumentType: _viewModel.selectedDocumentType,
          isLoadingDocumentTypes: _viewModel.isLoadingDocumentTypes,
          documentTypesError: _viewModel.documentTypesError,
          onRetryDocumentTypes: _viewModel.retryLoadDocumentTypes,
          nameController: _documentNameController,
          selectedFile: _viewModel.selectedFile,
          documents: _viewModel.documents,
          isUploading: _viewModel.isUploadingDocument,
          canUpload: _viewModel.canUploadDocument,
          errorMessage: _viewModel.documentError,
          onDocumentTypeChanged: _viewModel.setDocumentType,
          onChooseFile: _viewModel.pickDocument,
          onClearFile: _viewModel.clearSelectedFile,
          onUpload: _handleUploadDocument,
          onDeleteDocument: _viewModel.removeDocument,
        );
      case LeadDetailTab.tasks:
        return LeadTasksTab(
          tasks: _viewModel.filteredLeadTasks,
          totalTaskCount: _viewModel.taskCount,
          followUpCount: _viewModel.followUpTaskCount,
          notFollowUpCount: _viewModel.notFollowUpTaskCount,
          searchQuery: _viewModel.taskSearchQuery,
          selectedFilter: _viewModel.taskFollowUpFilter,
          isLoading: _viewModel.isLoadingTasks,
          onSearchChanged: _viewModel.setTaskSearchQuery,
          onFilterChanged: _viewModel.setTaskFollowUpFilter,
          onTaskTap: _openTask,
        );
      case LeadDetailTab.chat:
        return LeadChatTab(
          messages: _viewModel.chatMessages,
          controller: _chatController,
          onSend: _sendChat,
        );
    }
  }
}
