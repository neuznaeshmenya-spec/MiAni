/// Cleans raw OCR output from Anixart, jut.su, and similar anime list apps.
class OcrTextCleaner {
  const OcrTextCleaner._();

  static final RegExp _noiseOnlyPattern = RegExp(
    r'^(?:HD|FHD|Full\s*HD|4K|UHD|720p|1080p|480p|360p|WEB-?DL|BD|TV|OVA|ONA|ONA/OVA|'
    r'субтитры|озвучка|дубляж|онгоинг|вышло|анонс|заверш[её]н|просмотрено|'
    r'смотрю|в\s*планах|отложено|брошено|не\s*смотрю|удалить|сортировка|'
    r'поиск|фильтры|сериал|фильм|спешл|год|серий|серии|эп\.?|ep\.?|'
    r'watching|completed|planned|on\s*hold|dropped|ongoing|released|sub|dub|raw|'
    r'\d+\s*(?:из|/)\s*\d+|\d+[\.,]\d+|\d+:\d+|\d+\s*(?:мин|min|эп|ep|сер(?:ия|ий|ии)?)\.?)$',
    caseSensitive: false,
    unicode: true,
  );

  static final RegExp _leadingBulletPattern = RegExp(
    r'^[\s•·▪▸►▶★☆✓✔☑×✕\-–—|\\/]+',
    unicode: true,
  );

  static final RegExp _inlineBadgesPattern = RegExp(
    r'\b(?:Full\s*HD|FHD|UHD|HD|4K|1080p|720p|480p|360p|SUB|DUB|RAW)\b',
    caseSensitive: false,
    unicode: true,
  );

  static final RegExp _episodeSuffixPattern = RegExp(
    r'\s*(?:[-–—|•]\s*)?(?:\d+\s*(?:из|/)\s*\d+|\d+\s*(?:сери(?:я|й|и)|эп\.?|ep\.?))\s*$',
    caseSensitive: false,
    unicode: true,
  );

  static final RegExp _statusSuffixPattern = RegExp(
    r'\s*(?:[-–—|•]\s*)?(?:просмотрено|смотрю|в\s*планах|отложено|брошено|не\s*смотрю|онгоинг|вышло)\s*$',
    caseSensitive: false,
    unicode: true,
  );

  static final RegExp _yearBracketPattern = RegExp(
    r'\s*[\(\[]\s*(?:19|20)\d{2}\s*[\)\]]\s*$',
  );

  /// Cleans a single OCR line, returning `null` if it is noise or too short.
  static String? cleanLine(String raw) {
    var line = raw
        .replaceAll('\t', ' ')
        .replaceAll(_leadingBulletPattern, '')
        .replaceAll(_inlineBadgesPattern, '')
        .replaceAll(_episodeSuffixPattern, '')
        .replaceAll(_statusSuffixPattern, '')
        .replaceAll(_yearBracketPattern, '')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();

    if (line.length < 2) return null;
    if (_noiseOnlyPattern.hasMatch(line)) return null;

    // Require at least two letters (Cyrillic or Latin).
    final letters = RegExp(r'[a-zA-Zа-яА-ЯёЁ]').allMatches(line).length;
    if (letters < 2) return null;

    return line;
  }

  /// Splits raw text into cleaned, deduplicated candidate anime titles.
  static List<String> extractTitles(String rawText) {
    final seen = <String>{};
    final results = <String>[];

    for (final rawLine in rawText.split(RegExp(r'\r?\n'))) {
      final cleaned = cleanLine(rawLine);
      if (cleaned == null) continue;
      final normalized = cleaned.toLowerCase();
      if (seen.add(normalized)) {
        results.add(cleaned);
      }
    }
    return results;
  }
}
