import 'package:miani/core/config/app_config.dart';

class AppSettings {
  const AppSettings({
    this.localeCode = 'ru',
    this.autoSkipOpening = false,
    this.kodikTokenOverride = '',
    this.proxyUrlOverride = '',
  });

  final String localeCode;
  final bool autoSkipOpening;
  final String kodikTokenOverride;
  final String proxyUrlOverride;

  /// Effective Kodik token: user override takes precedence over build-time define.
  String get effectiveKodikToken {
    final override = kodikTokenOverride.trim();
    if (override.isNotEmpty) return override;
    return AppConfig.kodikToken.trim();
  }

  bool get hasKodikToken => effectiveKodikToken.isNotEmpty;

  /// Effective Cloudflare Worker proxy URL.
  String get effectiveProxyUrl {
    final override = AppConfig.normalizeProxyUrl(proxyUrlOverride);
    if (override.isNotEmpty) return override;
    return AppConfig.normalizeProxyUrl(AppConfig.streamProxyUrl);
  }

  AppSettings copyWith({
    String? localeCode,
    bool? autoSkipOpening,
    String? kodikTokenOverride,
    String? proxyUrlOverride,
  }) {
    return AppSettings(
      localeCode: localeCode ?? this.localeCode,
      autoSkipOpening: autoSkipOpening ?? this.autoSkipOpening,
      kodikTokenOverride: kodikTokenOverride ?? this.kodikTokenOverride,
      proxyUrlOverride: proxyUrlOverride ?? this.proxyUrlOverride,
    );
  }

  Map<String, dynamic> toJson() => {
        'localeCode': localeCode,
        'autoSkipOpening': autoSkipOpening,
        'kodikTokenOverride': kodikTokenOverride,
        'proxyUrlOverride': proxyUrlOverride,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        localeCode: (json['localeCode'] as String?) == 'en' ? 'en' : 'ru',
        autoSkipOpening: (json['autoSkipOpening'] as bool?) ?? false,
        kodikTokenOverride: (json['kodikTokenOverride'] as String?) ?? '',
        proxyUrlOverride: (json['proxyUrlOverride'] as String?) ?? '',
      );
}
