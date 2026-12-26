import 'dart:convert';
import 'package:miani/features/library/data/backup_io.dart';
import 'package:miani/features/library/domain/library_entry.dart';
import 'package:miani/features/settings/domain/app_settings.dart';

class BackupPayload {
  const BackupPayload({
    required this.entries,
    this.settings,
  });

  final List<LibraryEntry> entries;
  final AppSettings? settings;
}

/// Serializes and restores MiAni user data in a versioned JSON format.
class BackupService {
  const BackupService();

  static const int currentVersion = 1;

  String encode({
    required List<LibraryEntry> entries,
    AppSettings? settings,
  }) {
    final map = <String, dynamic>{
      'app': 'MiAni',
      'version': currentVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'entries': entries.map((e) => e.toJson()).toList(),
      if (settings != null)
        'settings': {
          'localeCode': settings.localeCode,
          'autoSkipOpening': settings.autoSkipOpening,
        },
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  BackupPayload decode(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('Backup root must be a JSON object');
    }
    final rawEntries = decoded['entries'];
    if (rawEntries is! List) {
      throw const FormatException('Missing entries array');
    }
    final entries = <LibraryEntry>[];
    for (final item in rawEntries) {
      if (item is! Map) continue;
      entries.add(LibraryEntry.fromJson(Map<String, dynamic>.from(item)));
    }
    AppSettings? settings;
    final rawSettings = decoded['settings'];
    if (rawSettings is Map) {
      settings = AppSettings.fromJson(Map<String, dynamic>.from(rawSettings));
    }
    return BackupPayload(entries: entries, settings: settings);
  }

  Future<bool> exportToFile({
    required List<LibraryEntry> entries,
    AppSettings? settings,
  }) {
    final date = DateTime.now().toIso8601String().substring(0, 10);
    return exportBackupFile(
      'miani-backup-$date.json',
      encode(entries: entries, settings: settings),
    );
  }

  Future<BackupPayload?> importFromFile() async {
    final raw = await importBackupFile();
    if (raw == null || raw.trim().isEmpty) return null;
    return decode(raw);
  }
}
