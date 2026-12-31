import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Menyalin gambar dari cache picker ke penyimpanan privat permanen aplikasi.
Future<String> storeEvidenceImage(XFile image) async {
  final appDirectory = await getApplicationDocumentsDirectory();
  final evidenceDirectory = Directory(p.join(appDirectory.path, 'evidence'));
  await evidenceDirectory.create(recursive: true);

  final extension = p.extension(image.path).isEmpty
      ? '.jpg'
      : p.extension(image.path).toLowerCase();
  final fileName = 'evidence_${DateTime.now().microsecondsSinceEpoch}$extension';
  final destination = p.join(evidenceDirectory.path, fileName);
  final savedFile = await File(image.path).copy(destination);
  return savedFile.path;
}

/// Menghapus foto bukti yang tidak lagi dipakai oleh laporan.
Future<void> deleteEvidenceImage(String? imagePath) async {
  if (imagePath == null || imagePath.isEmpty) return;
  try {
    final file = File(imagePath);
    if (await file.exists()) await file.delete();
  } catch (_) {
    // Pembersihan file bersifat tambahan; data laporan tetap dapat disimpan.
  }
}
