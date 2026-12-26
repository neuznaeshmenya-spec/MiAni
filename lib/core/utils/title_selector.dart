/// Selects the best title or description according to user locale priority.
///
/// When locale is Russian (`ru`), Russian text is preferred with fallback to
/// original/English/Japanese text. When locale is English (`en`), original or
/// English text is preferred with fallback to Russian.
class TitleSelector {
  const TitleSelector._();

  static String pickTitle({
    required String localeCode,
    String? russian,
    String? english,
    String? romaji,
    String? native,
  }) {
    final candidates = localeCode == 'ru'
        ? [russian, english, romaji, native]
        : [english, romaji, russian, native];

    for (final value in candidates) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    }
    return 'Untitled';
  }

  static String? pickDescription({
    required String localeCode,
    String? russian,
    String? english,
  }) {
    final candidates =
        localeCode == 'ru' ? [russian, english] : [english, russian];

    for (final value in candidates) {
      final cleaned = stripMarkup(value);
      if (cleaned.isNotEmpty) return cleaned;
    }
    return null;
  }

  /// Strips Shikimori BBCode tags and AniList HTML tags for plain text display.
  static String stripMarkup(String? input) {
    if (input == null || input.trim().isEmpty) return '';
    return input
        .replaceAll(RegExp(r'\[/?[^\]]+\]'), '')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&#039;', "'")
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
