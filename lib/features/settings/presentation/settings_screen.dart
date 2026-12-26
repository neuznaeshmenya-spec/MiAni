import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/features/auth/domain/app_user.dart';
import 'package:miani/features/auth/presentation/auth_controller.dart';
import 'package:miani/features/library/presentation/library_controller.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _kodikController = TextEditingController();
  final TextEditingController _proxyController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _kodikController.dispose();
    _proxyController.dispose();
    super.dispose();
  }

  void _syncControllers(String kodik, String proxy) {
    if (_initialized) return;
    _kodikController.text = kodik;
    _proxyController.text = proxy;
    _initialized = true;
  }

  Future<void> _exportJson() async {
    final l10n = AppLocalizations.of(context);
    final entries = ref.read(libraryControllerProvider).values.toList();
    final settings = ref.read(settingsControllerProvider);
    final backup = ref.read(backupServiceProvider);

    try {
      final exported = await backup.exportToFile(
        entries: entries,
        settings: settings,
      );
      if (!exported) {
        await Clipboard.setData(
          ClipboardData(text: backup.encode(entries: entries, settings: settings)),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsBackupExported)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  Future<void> _importJson() async {
    final l10n = AppLocalizations.of(context);
    final backup = ref.read(backupServiceProvider);
    try {
      final payload = await backup.importFromFile();
      if (payload == null) return;
      await _applyBackup(payload.entries, payload.settings?.localeCode,
          payload.settings?.autoSkipOpening);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsBackupInvalid)),
      );
    }
  }

  Future<void> _importJsonFromPaste() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsPasteJson),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(hintText: '{ "entries": [...] }'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(l10n.settingsImportJson),
          ),
        ],
      ),
    );
    controller.dispose();
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final payload = ref.read(backupServiceProvider).decode(raw);
      await _applyBackup(payload.entries, payload.settings?.localeCode,
          payload.settings?.autoSkipOpening);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsBackupInvalid)),
      );
    }
  }

  Future<void> _applyBackup(
    List<dynamic> entries,
    String? localeCode,
    bool? autoSkip,
  ) async {
    final l10n = AppLocalizations.of(context);
    final count = await ref
        .read(libraryControllerProvider.notifier)
        .importEntries(entries.cast());
    if (localeCode != null) {
      await ref.read(settingsControllerProvider.notifier).setLocale(localeCode);
    }
    if (autoSkip != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setAutoSkipOpening(autoSkip);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.settingsBackupImported(count))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final firebaseReady = ref.watch(firebaseReadyProvider);
    final userAsync = ref.watch(authUserProvider);
    final user = userAsync.maybeWhen(
      data: (u) => u,
      orElse: () => AppUser.guest,
    );

    _syncControllers(settings.kodikTokenOverride, settings.proxyUrlOverride);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _SectionTitle(l10n.settingsAccount),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppTheme.primarySoft,
                        backgroundImage: user.photoUrl != null
                            ? NetworkImage(user.photoUrl!)
                            : null,
                        child: user.photoUrl == null
                            ? const Icon(
                                Icons.person_outline_rounded,
                                color: AppTheme.primary,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.isGuest
                                  ? l10n.settingsGuestMode
                                  : (user.displayName ?? user.email ?? user.uid),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14.5,
                              ),
                            ),
                            if (!user.isGuest && user.email != null)
                              Text(
                                user.email!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!firebaseReady) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.settingsFirebaseNotConfigured,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (user.isGuest)
                        FilledButton.icon(
                          onPressed: !firebaseReady
                              ? null
                              : () async {
                                  try {
                                    await ref
                                        .read(authControllerProvider)
                                        .signInWithGoogle();
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('$e')),
                                    );
                                  }
                                },
                          icon: const Icon(Icons.login_rounded),
                          label: Text(l10n.settingsSignInGoogle),
                        )
                      else ...[
                        FilledButton.tonalIcon(
                          onPressed: () async {
                            await ref
                                .read(libraryControllerProvider.notifier)
                                .syncWithRemote();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.settingsSynced)),
                            );
                          },
                          icon: const Icon(Icons.sync_rounded),
                          label: Text(l10n.settingsSyncNow),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              ref.read(authControllerProvider).signOut(),
                          icon: const Icon(Icons.logout_rounded),
                          label: Text(l10n.settingsSignOut),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle(l10n.settingsGeneral),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(l10n.settingsLanguage),
                  trailing: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'ru',
                        label: Text(l10n.settingsLanguageRu),
                      ),
                      ButtonSegment(
                        value: 'en',
                        label: Text(l10n.settingsLanguageEn),
                      ),
                    ],
                    selected: {settings.localeCode},
                    onSelectionChanged: (sel) => ref
                        .read(settingsControllerProvider.notifier)
                        .setLocale(sel.first),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.fast_forward_rounded),
                  title: Text(l10n.settingsAutoSkipOp),
                  subtitle: Text(
                    l10n.settingsAutoSkipOpDesc,
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: settings.autoSkipOpening,
                  onChanged: (value) => ref
                      .read(settingsControllerProvider.notifier)
                      .setAutoSkipOpening(value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle(l10n.settingsBackup),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _exportJson,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text(l10n.settingsExportJson),
                  ),
                  OutlinedButton.icon(
                    onPressed: _importJson,
                    icon: const Icon(Icons.download_rounded),
                    label: Text(l10n.settingsImportJson),
                  ),
                  OutlinedButton.icon(
                    onPressed: _importJsonFromPaste,
                    icon: const Icon(Icons.content_paste_rounded),
                    label: Text(l10n.settingsPasteJson),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle(l10n.settingsSources),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.settingsKodikToken,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          settings.hasKodikToken
                              ? l10n.settingsKodikTokenActive
                              : l10n.settingsKodikTokenMissing,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _kodikController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: l10n.settingsKodikTokenHint,
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.settingsProxyUrl,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _proxyController,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      hintText: l10n.settingsProxyUrlHint,
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: () async {
                        final notifier =
                            ref.read(settingsControllerProvider.notifier);
                        await notifier.setKodikToken(_kodikController.text);
                        await notifier.setProxyUrl(_proxyController.text);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.save)),
                        );
                      },
                      child: Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle(l10n.settingsAbout),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l10n.appTitle),
              subtitle: Text(
                l10n.settingsAboutDesc,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppTheme.textSecondary,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
