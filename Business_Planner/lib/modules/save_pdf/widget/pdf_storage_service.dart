import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/model/savepdf_model.dart';


class PdfStorageService {
  static const _key = 'saved_pdfs';

  /// Load all saved PDFs (filters out deleted files from disk).
  Future<List<SavedPdfModel>> getAllPdfs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final List<SavedPdfModel> result = [];

    for (final item in raw) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        final pdf = SavedPdfModel.fromJson(map);
        // Only include if file still exists on disk
        if (File(pdf.path).existsSync()) {
          result.add(pdf);
        }
      } catch (_) {}
    }

    // Keep storage clean — remove stale entries
    await _persist(result);
    return result;
  }

  /// Add or update a PDF entry.
  Future<void> savePdf(SavedPdfModel pdf) async {
    final all = await getAllPdfs();
    // Replace if same path already exists
    final idx = all.indexWhere((p) => p.path == pdf.path);
    if (idx >= 0) {
      all[idx] = pdf;
    } else {
      all.insert(0, pdf); // newest first
    }
    await _persist(all);
  }

  /// Delete a PDF entry and optionally remove the file from disk.
  Future<void> deletePdf(String path, {bool deleteFile = true}) async {
    final all = await getAllPdfs();
    all.removeWhere((p) => p.path == path);
    await _persist(all);
    if (deleteFile) {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    }
  }

  Future<void> _persist(List<SavedPdfModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      list.map((p) => jsonEncode(p.toJson())).toList(),
    );
  }
}