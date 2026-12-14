import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart' as open_file;
import '../../app/widget/screen_top_bar.dart';
import '../../data/model/savepdf_model.dart';
import '../home/home_controller.dart';

class PdfListScreen extends StatelessWidget {
  const PdfListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Reload from disk every time screen is opened
    final controller = Get.find<HomeController>()..loadSavedPdfs();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: ScreenTopBar(
                title: 'Saved PDFs',
                onBack: () => Get.back(),
              ),
            ),
            Expanded(
              child: Obx(() {
                final pdfs = controller.savedPdfs;

                if (pdfs.isEmpty) {
                  return _EmptyState();
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: pdfs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final pdf = pdfs[index];
                    return _PdfCard(
                      pdf: pdf,
                      onOpen: () => _openPdf(pdf.path),
                      onDelete: () => _confirmDelete(context, controller, pdf),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPdf(String path) async {
    try {
      await open_file.OpenFile.open(path);
    } catch (e) {
      Get.snackbar(
        '❌ Cannot Open',
        'File may have been moved or deleted.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  void _confirmDelete(
      BuildContext context,
      HomeController controller,
      SavedPdfModel pdf,
      ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete PDF'),
        content: Text('Remove "${pdf.name}" from your saved PDFs?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Get.back();
              controller.deletePdf(pdf.path);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ── PDF Card ──────────────────────────────────────────────────────────────────

class _PdfCard extends StatelessWidget {
  final SavedPdfModel pdf;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _PdfCard({
    required this.pdf,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fileExists = File(pdf.path).existsSync();
    final dateStr = DateFormat('MMM d, yyyy • h:mm a').format(pdf.createdAt);

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: fileExists ? onOpen : null,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // PDF icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF4A72FF).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  fileExists
                      ? Icons.picture_as_pdf_rounded
                      : Icons.broken_image_outlined,
                  color: fileExists
                      ? const Color(0xFF4A72FF)
                      : theme.disabledColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),

              // Name + date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pdf.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fileExists ? dateStr : 'File not found',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: fileExists
                            ? theme.textTheme.bodySmall?.color
                            : const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),

              // Actions
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (fileExists)
                    IconButton(
                      icon: const Icon(Icons.open_in_new_rounded, size: 20),
                      color: const Color(0xFF4A72FF),
                      tooltip: 'Open',
                      onPressed: onOpen,
                    ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    color: const Color(0xFFEF4444),
                    tooltip: 'Delete',
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.picture_as_pdf_outlined,
            size: 72,
            color: theme.disabledColor,
          ),
          const SizedBox(height: 16),
          Text(
            'No PDFs yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Export a business plan to see it here.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}