import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/router/app_router.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

class MiAniApp extends ConsumerWidget {
  const MiAniApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = ref.watch(
      settingsControllerProvider.select((s) => s.localeCode),
    );

    return MaterialApp.router(
      title: 'MiAni',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      locale: Locale(localeCode),
      supportedLocales: const [
        Locale('ru'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: appRouter,
    );
  }
}
