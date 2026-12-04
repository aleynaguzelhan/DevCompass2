// Türk alfabesine göre sıralama ve harf başlığı.
const _alphabet = 'ABCÇDEFGĞHIİJKLMNOÖPQRSŞTUÜVWXYZ';

String _upper(String text) =>
    text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Terimin altında listeleneceği harf; harfle başlamıyorsa `#`.
String initialOf(String name) {
  if (name.isEmpty) return '#';
  final first = _upper(name.substring(0, 1));
  return _alphabet.contains(first) ? first : '#';
}

int compareTurkish(String a, String b) {
  final left = _upper(a);
  final right = _upper(b);
  for (var i = 0; i < left.length && i < right.length; i++) {
    // Alfabede olmayanlar (boşluk, rakam) harflerden önce gelir.
    final x = _alphabet.indexOf(left[i]);
    final y = _alphabet.indexOf(right[i]);
    if (x != y) return x.compareTo(y);
    if (x < 0 && left[i] != right[i]) return left[i].compareTo(right[i]);
  }
  return left.length.compareTo(right.length);
}
