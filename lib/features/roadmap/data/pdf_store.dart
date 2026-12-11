import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Alan adından güvenli bir dosya adı gövdesi üretir.
String pdfBaseName(String areaName) {
  final safe = areaName
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), '-');
  return 'CodeAtlas-${safe.isEmpty ? 'yol-haritasi' : safe}';
}

/// [directory] içine yazar; aynı ad varsa üzerine yazmaz, "(2)" ekler.
Future<File> writePdf(
  Directory directory,
  String areaName,
  Uint8List bytes,
) async {
  await directory.create(recursive: true);
  final base =
      '${directory.path}${Platform.pathSeparator}'
      '${pdfBaseName(areaName)}';
  var file = File('$base.pdf');
  for (var i = 2; await file.exists(); i++) {
    file = File('$base ($i).pdf');
  }
  return file.writeAsBytes(bytes, flush: true);
}

/// PDF'i kaydedip tam yolunu döndürür. Testlerde değiştirilir.
typedef PdfSaver = Future<String> Function(String areaName, Uint8List bytes);

/// Dosyayı varsayılan uygulamayla açar; açılamazsa `false`.
typedef FileOpener = Future<bool> Function(String path);

final pdfSaverProvider = Provider<PdfSaver>(
  (ref) => (areaName, bytes) async {
    // Windows'ta kullanıcının İndirilenler klasörü.
    final directory =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    return (await writePdf(directory, areaName, bytes)).path;
  },
);

final fileOpenerProvider = Provider<FileOpener>(
  (ref) => (path) async {
    try {
      return await launchUrl(Uri.file(path));
    } catch (_) {
      return false;
    }
  },
);
