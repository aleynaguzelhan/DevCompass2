import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Bağlantıyı tarayıcıda açar; açılamazsa `false`. Testlerde değiştirilir.
typedef LinkOpener = Future<bool> Function(String url);

/// Sunucudan gelen adres yalnızca web bağlantısıysa açılır.
Uri? webUri(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
    return null;
  }
  return uri;
}

final linkOpenerProvider = Provider<LinkOpener>(
  (ref) => (url) async {
    final uri = webUri(url);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  },
);
