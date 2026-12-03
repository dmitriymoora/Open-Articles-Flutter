import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/article_model.dart';
import '../dto/stored_article_dto.dart';

abstract interface class LocalArticleDataSource {
  Future<List<ArticleModel>?> readCatalog(String query);
  Future<void> saveCatalog(String query, List<ArticleModel> articles);
  Future<ArticleModel?> readDetail(String id);
  Future<void> saveDetail(ArticleModel article);
  Future<List<ArticleModel>> readFavorites();
  Future<void> saveFavorites(List<ArticleModel> articles);
}

class PreferencesArticleDataSource implements LocalArticleDataSource {
  PreferencesArticleDataSource(this._preferences);

  static const _catalogKey = 'articles.catalog';
  static const _detailPrefix = 'articles.detail.';
  static const _favoritesKey = 'articles.favorites';
  final SharedPreferencesAsync _preferences;

  @override
  Future<List<ArticleModel>?> readCatalog(String query) =>
      _read(_queryKey(query));

  @override
  Future<void> saveCatalog(String query, List<ArticleModel> articles) =>
      _write(_queryKey(query), articles);

  String _queryKey(String query) => query.isEmpty
      ? _catalogKey
      : '$_catalogKey.${Uri.encodeComponent(query.toLowerCase())}';

  @override
  Future<ArticleModel?> readDetail(String id) async =>
      (await _read('$_detailPrefix$id'))?.firstOrNull;

  @override
  Future<void> saveDetail(ArticleModel article) =>
      _write('$_detailPrefix${article.id}', [article]);

  @override
  Future<List<ArticleModel>> readFavorites() async =>
      await _read(_favoritesKey) ?? const [];

  @override
  Future<void> saveFavorites(List<ArticleModel> articles) =>
      _write(_favoritesKey, articles);

  Future<List<ArticleModel>?> _read(String key) async {
    try {
      final stored = await _preferences.getString(key);
      if (stored == null) return null;
      final items = jsonDecode(stored) as List<dynamic>;
      return [
        for (final item in items)
          StoredArticleDto.fromJson(item as Map<String, dynamic>).toModel(),
      ];
    } on Exception {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> _write(String key, List<ArticleModel> articles) =>
      _preferences.setString(key, encodeArticles(articles));
}

String encodeArticles(List<ArticleModel> articles) => jsonEncode([
  for (final article in articles) StoredArticleDto.fromModel(article).toJson(),
]);
