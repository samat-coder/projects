import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart' as open_file;
import '../model/plan_model.dart';
import '../model/savepdf_model.dart';
import 'ad_manager.dart';

class PdfService {
  // ── Brand Colors ──────────────────────────────────────────────────
  static const _primary = PdfColor.fromInt(0xFF4A72FF);
  static const _dark = PdfColor.fromInt(0xFF1A1A2E);
  static const _grey = PdfColor.fromInt(0xFF6B7280);
  static const _lightBg = PdfColor.fromInt(0xFFF8F9FE);
  static const _white = PdfColors.white;
  static String? lastGeneratedPath;
  static List<SavedPdfModel> savedPdfs = [];

  // ── Section config ────────────────────────────────────────────────
  static const _sectionMeta = {
    'market_research': ('Market Research', PdfColor.fromInt(0xFF4A72FF)),
    'investment_setup': (
      'Investment & Setup Cost',
      PdfColor.fromInt(0xFFF59E0B),
    ),
    'revenue_profit': (
      'Revenue & Profit Analysis',
      PdfColor.fromInt(0xFF10B981),
    ),
    'expenses': ('Expenses Breakdown', PdfColor.fromInt(0xFFEF4444)),
    'marketing': ('Marketing Strategy', PdfColor.fromInt(0xFF8B5CF6)),
    'risk_analysis': ('Risk Analysis', PdfColor.fromInt(0xFFD97706)),
    'growth_plan': ('Growth & Expansion Plan', PdfColor.fromInt(0xFF0EA5E9)),
  };

  /// Generate a professional PDF file and return its path.
  static Future<File> generatePdf(BusinessPlanReport report) async {

    final regularFont = pw.Font.ttf(
      await rootBundle.load('assets/font/NataSans-Regular.ttf'),
    );

    final boldFont = pw.Font.ttf(
      await rootBundle.load('assets/font/NataSans-Bold.ttf'),
    );

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
      author: 'Business Planner Pro',
      title: '${report.businessName.replaceAll('₹', 'Rs.')} — Business Plan',
      subject: 'AI-Generated Business Plan Report',
    );
    // ── PAGE 1: Cover ─────────────────────────────────────────────
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => _buildCoverPage(report),
      ),
    );

    // ── CONTENT PAGES ─────────────────────────────────────────────
    final sectionKeys = [
      'market_research',
      'investment_setup',
      'revenue_profit',
      'expenses',
      'marketing',
      'risk_analysis',
      'growth_plan',
    ];

    int sectionNumber = 1;
    for (final key in sectionKeys) {
      final content = report.sections[key];
      if (content == null || content.trim().isEmpty) continue;

      final meta = _sectionMeta[key];
      final title = meta?.$1 ?? key;
      final color = meta?.$2 ?? _primary;

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(40, 40, 40, 50),
          header: (context) => _pageHeader(report.businessName.replaceAll('₹', 'Rs.')),
          footer: (context) => _pageFooter(context),
          build: (context) => [
            _sectionBlock(sectionNumber, title.replaceAll('₹', 'Rs.'), content, color),
          ],
        ),
      );
      sectionNumber++;
    }

    // ── SAVE TO FILE ──────────────────────────────────────────────
    final dir = await getApplicationDocumentsDirectory();
    final safeName = report.businessName
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();
    final filePath = '${dir.path}/${safeName}_business_plan.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  static Future<void> openSavedPdf() async {
    if (lastGeneratedPath == null || !File(lastGeneratedPath!).existsSync()) {
      throw Exception("No PDF found");
    }

    await open_file.OpenFile.open(lastGeneratedPath!);
  }

  /// Generate + open the PDF file.
  static Future<void> exportAndOpen(BusinessPlanReport report) async {
    final file = await generatePdf(report);
    await open_file.OpenFile.open(file.path);
  }

  /// Open an already generated PDF file.
  static Future<void> openGeneratedFile(File file) async {
    // Suppress the next App Open Ad so the external PDF viewer
    // return-to-app event doesn't trigger an unwanted ad.
    AdManager.instance.suppressNextAppOpenAd();
    await open_file.OpenFile.open(file.path);
  }

  /// Generate + share the PDF via system share sheet.
  static Future<void> exportAndShare(BusinessPlanReport report) async {
    final file = await generatePdf(report);
    await Share.shareXFiles(
      [XFile(file.path)],
      text:
          'Check out this AI-generated business plan for ${report.businessName}!',
      subject: '${report.businessName} — Business Plan',
    );
  }

  /// Share an already generated PDF file via the system share sheet.
  static Future<void> shareGeneratedFile(File file, BusinessPlanReport report) async {
    // Suppress the next App Open Ad so returning from the share sheet
    // doesn't trigger an unwanted ad.
    AdManager.instance.suppressNextAppOpenAd();
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Check out this AI-generated business plan for ${report.businessName}!',
      subject: '${report.businessName} — Business Plan',
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // COVER PAGE
  // ─────────────────────────────────────────────────────────────────

  static pw.Widget _buildCoverPage(BusinessPlanReport report) {
    final date =
        '${report.createdAt.day}/${report.createdAt.month}/${report.createdAt.year}';

    return pw.Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const pw.BoxDecoration(color: _dark),
      child: pw.Stack(
        children: [
          // Decorative accent bar
          pw.Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: pw.Container(width: 8, color: _primary),
          ),

          // Main content
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(60, 80, 60, 60),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Logo / Brand
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: pw.BoxDecoration(
                    color: _primary,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Text(
                    'BUSINESS PLANNER PRO',
                    style: pw.TextStyle(
                      color: _white,
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),

                pw.SizedBox(height: 80),

                // Subtitle
                pw.Text(
                  'AI-Generated Business Plan',
                  style: const pw.TextStyle(
                    color: PdfColor.fromInt(0xFF9CA3AF),
                    fontSize: 14,
                  ),
                ),

                pw.SizedBox(height: 12),

                // Business Name
                pw.Text(
                  report.businessName.replaceAll('₹', 'Rs.'),
                  style: pw.TextStyle(
                    color: _white,
                    fontSize: 42,
                    fontWeight: pw.FontWeight.bold,
                    lineSpacing: 6,
                  ),
                ),

                pw.SizedBox(height: 24),

                // Accent line
                pw.Container(
                  width: 80,
                  height: 4,
                  decoration: pw.BoxDecoration(
                    color: _primary,
                    borderRadius: pw.BorderRadius.circular(2),
                  ),
                ),

                pw.SizedBox(height: 40),

                // Meta info chips
                pw.Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    _coverChip('Location', report.location.replaceAll('₹', 'Rs.')),
                    _coverChip('Budget', report.budget.replaceAll('₹', 'Rs.')),
                    _coverChip('Generated', date),
                  ],
                ),

                pw.Spacer(),

                // Footer
                pw.Container(
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    color: const PdfColor.fromInt(0xFF1F2937),
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Confidential Business Document',
                              style: pw.TextStyle(
                                color: _white,
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              'This report was generated using AI-powered market analysis and business intelligence.',
                              style: const pw.TextStyle(
                                color: PdfColor.fromInt(0xFF9CA3AF),
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _coverChip(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFF1F2937),
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: const PdfColor.fromInt(0xFF374151)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label.toUpperCase(),
            style: pw.TextStyle(
              color: const PdfColor.fromInt(0xFF9CA3AF),
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              color: _white,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // PAGE HEADER & FOOTER
  // ─────────────────────────────────────────────────────────────────

  static pw.Widget _pageHeader(String businessName) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFE5E7EB), width: 1),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            businessName,
            style: pw.TextStyle(
              color: _dark,
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(
            'Business Planner Pro',
            style: const pw.TextStyle(color: _grey, fontSize: 9),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pageFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColor.fromInt(0xFFE5E7EB), width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Confidential',
            style: const pw.TextStyle(color: _grey, fontSize: 8),
          ),
          pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: pw.TextStyle(
              color: _grey,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // SECTION BLOCK
  // ─────────────────────────────────────────────────────────────────

  static pw.Widget _sectionBlock(
    int number,
    String title,
    String content,
    PdfColor color,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Section header
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            color: _lightBg,
            border: pw.Border(left: pw.BorderSide(color: color, width: 4)),
          ),

          child: pw.Row(
            children: [
              // Section number circle
              pw.Container(
                width: 28,
                height: 28,
                decoration: pw.BoxDecoration(
                  color: color,
                  shape: pw.BoxShape.circle,
                ),
                alignment: pw.Alignment.center,
                child: pw.Text(
                  '$number',
                  style: pw.TextStyle(
                    color: _white,
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Text(
                  title,
                  style: pw.TextStyle(
                    color: _dark,
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        pw.SizedBox(height: 16),

        // Section body — parse markdown-like content
        ..._parseContent(content),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // MARKDOWN-LIKE PARSER
  // ─────────────────────────────────────────────────────────────────

  static List<pw.Widget> _parseContent(String raw) {
    final lines = raw.split('\n');
    final widgets = <pw.Widget>[];

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        widgets.add(pw.SizedBox(height: 6));
        continue;
      }

      // Heading: ### or ##
      if (trimmed.startsWith('### ')) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 12, bottom: 4),
            child: pw.Text(
              _stripMarkdown(trimmed.substring(4)),
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: _dark,
              ),
            ),
          ),
        );
      } else if (trimmed.startsWith('## ')) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
            child: pw.Text(
              _stripMarkdown(trimmed.substring(3)),
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: _dark,
              ),
            ),
          ),
        );
      }
      // Bullet point: - or *
      else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        widgets.add(_bulletPoint(trimmed.substring(2)));
      }
      // Numbered list: 1. 2. etc
      else if (RegExp(r'^\d+\.\s').hasMatch(trimmed)) {
        final text = trimmed.replaceFirst(RegExp(r'^\d+\.\s'), '');
        widgets.add(_numberedPoint(trimmed.split('.').first, text));
      }
      // Bold line: **text**
      else if (trimmed.startsWith('**') && trimmed.endsWith('**')) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 6, bottom: 2),
            child: pw.Text(
              trimmed.replaceAll('**', ''),
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: _dark,
              ),
            ),
          ),
        );
      }
      // Regular paragraph
      else {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Text(
              _stripMarkdown(trimmed),
              style: const pw.TextStyle(
                fontSize: 10,
                color: _dark,
                lineSpacing: 4,
              ),
            ),
          ),
        );
      }
    }

    return widgets;
  }

  static pw.Widget _bulletPoint(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(left: 12, bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 5,
            height: 5,
            margin: const pw.EdgeInsets.only(top: 4, right: 10),
            decoration: const pw.BoxDecoration(
              color: _primary,
              shape: pw.BoxShape.circle,
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              _stripMarkdown(text),
              style: const pw.TextStyle(
                fontSize: 10,
                color: _dark,
                lineSpacing: 4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _numberedPoint(String number, String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(left: 12, bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 18,
            height: 18,
            margin: const pw.EdgeInsets.only(right: 8),
            decoration: pw.BoxDecoration(
              color: _primary,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            alignment: pw.Alignment.center,
            child: pw.Text(
              number,
              style: pw.TextStyle(
                fontSize: 8,
                color: _white,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              _stripMarkdown(text),
              style: const pw.TextStyle(
                fontSize: 10,
                color: _dark,
                lineSpacing: 4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Remove common markdown syntax like **bold**, *italic*, etc.
  static String _stripMarkdown(String text) {
    final cleanText = text.replaceAll('₹', 'Rs.');
    return cleanText
        .replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (match) => match.group(1) ?? '')
        .replaceAllMapped(RegExp(r'\*(.+?)\*'), (match) => match.group(1) ?? '')
        .replaceAllMapped(RegExp(r'__(.+?)__'), (match) => match.group(1) ?? '')
        .replaceAllMapped(RegExp(r'_(.+?)_'), (match) => match.group(1) ?? '')
        .replaceAll(RegExp(r'#+\s*'), '')
        .trim();
  }
}
