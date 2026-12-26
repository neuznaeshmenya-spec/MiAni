import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:miani/features/catalog/presentation/anime_detail_screen.dart';
import 'package:miani/features/catalog/presentation/home_screen.dart';
import 'package:miani/features/library/presentation/lists_screen.dart';
import 'package:miani/features/player/presentation/player_screen.dart';
import 'package:miani/features/search/presentation/ocr_import_screen.dart';
import 'package:miani/features/search/presentation/search_screen.dart';
import 'package:miani/features/settings/presentation/settings_screen.dart';
import 'package:miani/l10n/app_localizations.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _AppShellScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, _) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (_, _) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/lists',
              builder: (_, _) => const ListsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (_, _) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/anime/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        final ep = int.tryParse(state.uri.queryParameters['ep'] ?? '');
        final t = int.tryParse(state.uri.queryParameters['t'] ?? '');
        return AnimeDetailScreen(
          shikimoriId: id,
          initialEpisode: ep,
          initialPositionSeconds: t,
        );
      },
    ),
    GoRoute(
      path: '/player/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        final ep = int.tryParse(state.uri.queryParameters['ep'] ?? '');
        final t = int.tryParse(state.uri.queryParameters['t'] ?? '');
        return PlayerScreen(
          shikimoriId: id,
          initialEpisode: ep,
          initialPositionSeconds: t,
        );
      },
    ),
    GoRoute(
      path: '/ocr-import',
      builder: (_, _) => const OcrImportScreen(),
    ),
  ],
);

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined),
              selectedIcon: const Icon(Icons.explore_rounded),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.search_outlined),
              selectedIcon: const Icon(Icons.search_rounded),
              label: l10n.navSearch,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bookmarks_outlined),
              selectedIcon: const Icon(Icons.bookmarks_rounded),
              label: l10n.navLists,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
