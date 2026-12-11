/// Türkçe harf ve büyük/küçük farkını yok sayan sade biçim.
String foldForSearch(String text) {
  const map = {
    'İ': 'i', 'I': 'i', 'ı': 'i', 'Ş': 's', 'ş': 's', 'Ğ': 'g', 'ğ': 'g', //
    'Ü': 'u', 'ü': 'u', 'Ö': 'o', 'ö': 'o', 'Ç': 'c', 'ç': 'c', 'Â': 'a', //
    'â': 'a',
  };
  return text.split('').map((c) => map[c] ?? c.toLowerCase()).join();
}

/// Sorgudaki her kelime alanlardan birinde geçiyorsa eşleşir.
bool matchesQuery(String query, Iterable<String?> fields) {
  final haystack = foldForSearch(fields.nonNulls.join(' '));
  return foldForSearch(
    query,
  ).split(' ').where((w) => w.isNotEmpty).every(haystack.contains);
}
