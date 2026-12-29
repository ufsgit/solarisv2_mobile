import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/calendar_dropdown.dart';
import '../detailed_page_model.dart';

/// Documents tab allowing users to choose a type, name, file, and upload it.
class LeadDocumentsTab extends StatelessWidget {
  const LeadDocumentsTab({
    super.key,
    required this.leadName,
    required this.documentTypes,
    required this.selectedDocumentType,
    required this.isLoadingDocumentTypes,
    this.documentTypesError,
    required this.onRetryDocumentTypes,
    required this.nameController,
    required this.selectedFile,
    required this.documents,
    required this.isUploading,
    required this.canUpload,
    this.errorMessage,
    required this.onDocumentTypeChanged,
    required this.onChooseFile,
    required this.onClearFile,
    required this.onUpload,
    required this.onDeleteDocument,
  });

  final String leadName;
  final List<DocumentTypeOption> documentTypes;
  final DocumentTypeOption? selectedDocumentType;
  final bool isLoadingDocumentTypes;
  final String? documentTypesError;
  final VoidCallback onRetryDocumentTypes;
  final TextEditingController nameController;
  final PickedDocumentFile? selectedFile;
  final List<LeadDocumentItem> documents;
  final bool isUploading;
  final bool canUpload;
  final String? errorMessage;
  final ValueChanged<DocumentTypeOption> onDocumentTypeChanged;
  final VoidCallback onChooseFile;
  final VoidCallback onClearFile;
  final VoidCallback onUpload;
  final ValueChanged<String> onDeleteDocument;

  static const Color _orangeAccent = Color(0xFFC25219);
  static const Color _peachBg = Color(0xFFFFF1EB);

  @override
  Widget build(BuildContext context) {
    final fileCountLabel =
        '${documents.length} ${documents.length == 1 ? 'file' : 'files'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(Responsive.r(18, min: 15, max: 22)),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5EAF2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: Responsive.r(44, min: 40, max: 48),
                    height: Responsive.r(44, min: 40, max: 48),
                    decoration: BoxDecoration(
                      color: _peachBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.folder_outlined,
                      size: 22,
                      color: _orangeAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Lead Documents',
                                style: TextStyle(
                                  fontSize: Responsive.sp(
                                    16.5,
                                    min: 15,
                                    max: 18.5,
                                  ),
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _peachBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                fileCountLabel,
                                style: TextStyle(
                                  fontSize: Responsive.sp(
                                    11.5,
                                    min: 10.5,
                                    max: 12.5,
                                  ),
                                  fontWeight: FontWeight.w700,
                                  color: _orangeAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Uploaded files, verification documents, and attachments for $leadName',
                          style: TextStyle(
                            fontSize: Responsive.sp(12, min: 11, max: 13.5),
                            color: const Color(0xFF64748B),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Document Type',
                style: TextStyle(
                  fontSize: Responsive.sp(13, min: 12, max: 14.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              if (isLoadingDocumentTypes)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDCE3EC)),
                  ),
                  child: const Row(
                    children: [
                      CupertinoActivityIndicator(radius: 8),
                      SizedBox(width: 10),
                      Text(
                        'Loading document types...',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                )
              else if (documentTypes.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDCE3EC)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          documentTypesError ?? 'No document types available',
                          style: TextStyle(
                            fontSize: 13,
                            color: documentTypesError != null
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: onRetryDocumentTypes,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else
                DropdownButtonFormField<int>(
                  key: ValueKey('doc_type_${selectedDocumentType?.id}'),
                  initialValue: documentTypes.any(
                    (type) => type.id == selectedDocumentType?.id,
                  )
                      ? selectedDocumentType?.id
                      : documentTypes.first.id,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF334155),
                  ),
                  style: TextStyle(
                    fontSize: Responsive.sp(14.5, min: 13.5, max: 16),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFDCE3EC)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.3,
                      ),
                    ),
                  ),
                  items: documentTypes
                      .map(
                        (type) => DropdownMenuItem<int>(
                          value: type.id,
                          child: Text(
                            type.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (selectedId) {
                    if (selectedId == null) return;
                    final match = documentTypes
                        .where((type) => type.id == selectedId)
                        .firstOrNull;
                    if (match != null) onDocumentTypeChanged(match);
                  },
                ),
              const SizedBox(height: 18),
              Text(
                'Document Name (optional)',
                style: TextStyle(
                  fontSize: Responsive.sp(13, min: 12, max: 14.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                style: TextStyle(
                  fontSize: Responsive.sp(14, min: 13, max: 15.5),
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Defaults to selected file name',
                  hintStyle: TextStyle(
                    fontSize: Responsive.sp(14, min: 13, max: 15.5),
                    color: const Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFDCE3EC)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.3,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Select File',
                style: TextStyle(
                  fontSize: Responsive.sp(13, min: 12, max: 14.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              CustomPaint(
                painter: const _DashedRoundedPainter(
                  color: Color(0xFFCBD5E1),
                  radius: 12,
                  strokeWidth: 1.2,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Material(
                        color: const Color(0xFFECEFF4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                          side: const BorderSide(color: Color(0xFF94A3B8)),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(4),
                          onTap: isUploading ? null : onChooseFile,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              'Choose File',
                              style: TextStyle(
                                fontSize: Responsive.sp(
                                  13,
                                  min: 12,
                                  max: 14,
                                ),
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: selectedFile == null
                            ? Text(
                                'No file chosen',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: Responsive.sp(
                                    13,
                                    min: 12,
                                    max: 14.5,
                                  ),
                                  color: const Color(0xFF64748B),
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    selectedFile!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(
                                        13,
                                        min: 12,
                                        max: 14,
                                      ),
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    selectedFile!.formattedSize,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      if (selectedFile != null && !isUploading)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Color(0xFF64748B),
                          ),
                          onPressed: onClearFile,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Supported: PDF, Word, Excel, CSV, TXT, Images, Audio, Video (max 16 MB)',
                style: TextStyle(
                  fontSize: Responsive.sp(11.5, min: 10.5, max: 13),
                  color: const Color(0xFF64748B),
                  height: 1.35,
                ),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  errorMessage!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: Responsive.r(48, min: 44, max: 52),
                child: FilledButton(
                  onPressed: canUpload ? onUpload : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    disabledBackgroundColor: const Color(0xFFDCEAFE),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: const Color(0xFF1D4ED8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: isUploading
                      ? const CupertinoActivityIndicator(
                          color: Colors.white,
                          radius: 10,
                        )
                      : Text(
                          'Upload Document',
                          style: TextStyle(
                            fontSize: Responsive.sp(15, min: 14, max: 16),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
        if (documents.isNotEmpty) ...[
          const SizedBox(height: 14),
          ...documents.map(
            (doc) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _UploadedDocumentTile(
                document: doc,
                onDelete: () => onDeleteDocument(doc.id),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _UploadedDocumentTile extends StatelessWidget {
  const _UploadedDocumentTile({
    required this.document,
    required this.onDelete,
  });

  final LeadDocumentItem document;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final accent = document.accentColor;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(document.icon, size: 20, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        document.documentType,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                    Text(
                      '${document.formattedSize} • ${formatDateDmy(document.uploadedAt)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: Color(0xFFEF4444),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRoundedPainter extends CustomPainter {
  const _DashedRoundedPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(strokeWidth / 2);

    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    const dashWidth = 5.0;
    const dashSpace = 4.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
