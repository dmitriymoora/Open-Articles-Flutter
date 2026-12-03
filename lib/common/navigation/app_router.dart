import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:open_articles_flutter/common/widgets/app_scaffold.dart';
import 'package:open_articles_flutter/features/article/presentation/view/article_detail_screen.dart';
import 'package:open_articles_flutter/features/article/presentation/view/article_list_screen.dart';
import 'package:open_articles_flutter/features/article/presentation/view/favorites_screen.dart';
import 'package:open_articles_flutter/l10n/app_localizations.dart';

abstract final class AppRoutes {
  static const list = '/';
  static const favorites = '/favorites';

  static String detail(String id, {required bool inFavorites}) =>
      '${inFavorites ? favorites : ''}/article/${Uri.encodeComponent(id)}';

  static bool isFavorites(Uri uri) =>
      uri.pathSegments.firstOrNull == 'favorites';
}

abstract final class AppRouter {
  static final router = GoRouter(
    routes: [
      ShellRoute(
        builder: (_, state, child) => _CatalogShell(
          inFavorites: AppRoutes.isFavorites(state.uri),
          hasDetail: state.pathParameters.containsKey('id'),
          detail: child,
        ),
        routes: [_section(AppRoutes.list), _section(AppRoutes.favorites)],
      ),
    ],
    errorBuilder: (context, _) => AppScaffold(
      body: Center(child: Text(AppLocalizations.of(context).pageNotFound)),
    ),
  );

  static GoRoute _section(String path) => GoRoute(
    path: path,
    pageBuilder: (context, state) => NoTransitionPage(
      key: state.pageKey,
      child: Center(child: Text(AppLocalizations.of(context).selectArticle)),
    ),
    routes: [
      GoRoute(
        path: 'article/:id',
        pageBuilder: (_, state) {
          final id = state.pathParameters['id']!;
          return NoTransitionPage(
            key: ValueKey((path, id)),
            child: ArticleDetailScreen(id: id),
          );
        },
      ),
    ],
  );
}

class _CatalogShell extends StatelessWidget {
  const _CatalogShell({
    required this.inFavorites,
    required this.hasDetail,
    required this.detail,
  });

  final bool inFavorites;
  final bool hasDetail;
  final Widget detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 840;
        return AppScaffold(
          maxWidth: wide ? 1440 : AppScaffold.maxContentWidth,
          leading: hasDetail && !wide
              ? BackButton(onPressed: () => context.pop())
              : null,
          navigation: NavigationBar(
            selectedIndex: inFavorites ? 1 : 0,
            onDestinationSelected: (index) {
              if (index == (inFavorites ? 1 : 0)) return;
              context.go(index == 1 ? AppRoutes.favorites : AppRoutes.list);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.article_outlined),
                label: l10n.catalog,
              ),
              NavigationDestination(
                icon: const Icon(Icons.star_outline),
                label: l10n.favorites,
              ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, body) {
                final leftWidth = wide ? body.maxWidth * 0.4 : body.maxWidth;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: 0,
                      width: leftWidth,
                      child: Offstage(
                        offstage: !wide && hasDetail,
                        child: IndexedStack(
                          sizing: StackFit.expand,
                          index: inFavorites ? 1 : 0,
                          children: const [
                            ArticleListScreen(),
                            FavoritesScreen(),
                          ],
                        ),
                      ),
                    ),
                    if (wide)
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: leftWidth,
                        child: const VerticalDivider(width: 1),
                      ),
                    Positioned(
                      key: const ValueKey('detail-pane'),
                      top: 0,
                      bottom: 0,
                      left: wide ? leftWidth + 1 : 0,
                      right: 0,
                      child: Offstage(
                        offstage: !wide && !hasDetail,
                        child: detail,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
