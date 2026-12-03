import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'common/settings/settings_store.dart';
import 'features/article/data/data_sources/local_article_data_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsStore(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    ),
  );
  final local = PreferencesArticleDataSource(SharedPreferencesAsync());
  final favorites = await local.readFavorites();
  runApp(App(settings: settings, local: local, favorites: favorites));
}
