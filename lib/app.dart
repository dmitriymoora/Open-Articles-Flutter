import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_articles_flutter/common/navigation/app_router.dart';
import 'package:open_articles_flutter/common/network/dio_client.dart';
import 'package:open_articles_flutter/common/settings/settings_cubit.dart';
import 'package:open_articles_flutter/common/settings/settings_state.dart';
import 'package:open_articles_flutter/common/theme/app_theme.dart';
import 'package:open_articles_flutter/features/article/data/api/article_api.dart';
import 'package:open_articles_flutter/features/article/data/article_repository.dart';
import 'package:open_articles_flutter/features/article/data/data_sources/network_article_data_source.dart';
import 'package:open_articles_flutter/features/article/domain/i_article_repository.dart';
import 'package:open_articles_flutter/features/article/presentation/bloc/list/article_list_cubit.dart';
import 'package:open_articles_flutter/l10n/app_localizations.dart';

import 'common/settings/settings_store.dart';
import 'features/article/data/data_sources/local_article_data_source.dart';
import 'features/article/domain/article_model.dart';
import 'features/article/presentation/bloc/favorites_cubit.dart';

import 'features/article/domain/i_favorites_repository.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.settings,
    required this.local,
    required this.favorites,
    required this.favoritesRepository,
  });

  final SettingsStore settings;
  final LocalArticleDataSource local;
  final List<ArticleModel> favorites;
  final IFavoritesRepository favoritesRepository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<IArticleRepository>(
      create: (_) => ArticleRepository(
        NetworkArticleDataSource(ArticleApi(DioClient.create())),
        local,
      ),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                ArticleListCubit(context.read<IArticleRepository>())..load(),
          ),
          BlocProvider(create: (_) => SettingsCubit(settings)),
          BlocProvider(
            create: (_) => FavoritesCubit(favoritesRepository, favorites),
          ),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settings) => MaterialApp.router(
            routerConfig: AppRouter.router,
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            locale: settings.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
  }
}
