class SearchKeywordService {
  static String normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static List<String> tokensForQuery(String query) {
    final normalized = normalize(query);
    if (normalized.isEmpty) return const [];
    final words = normalized.split(' ').where((w) => w.isNotEmpty).toList();
    final tokens = <String>{};
    for (final word in words) {
      if (word.length >= 2) tokens.add(word);
      final prefixLimit = word.length < 4 ? word.length : 4;
      for (var i = 3; i <= prefixLimit; i++) {
        tokens.add(word.substring(0, i));
      }
    }
    return tokens.toList();
  }
}
