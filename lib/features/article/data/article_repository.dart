import 'package:open_articles_flutter/features/article/data/data_sources/i_article_data_source.dart';
import 'package:open_articles_flutter/features/article/data/mappers/article_mapper.dart';
import 'package:open_articles_flutter/features/article/domain/article_model.dart';
import 'package:open_articles_flutter/features/article/domain/article_page.dart';
import 'package:open_articles_flutter/features/article/domain/i_article_repository.dart';

import 'package:open_articles_flutter/common/network/load_exception.dart';

import 'data_sources/local_article_data_source.dart';

class ArticleRepository implements IArticleRepository {
  ArticleRepository(this._dataSource, this._local);

  final IArticleDataSource _dataSource;
  final LocalArticleDataSource _local;
  Future<void> _catalogWrite = Future.value();

  static const int _pageSize = 20;
  static const int _relatedLimit = 6;

  static const int _maxResults = 1000;

  static const String _defaultQuery =
      'bibjson.subject.term:"Electronic computers. Computer science"';

  @override
  Future<ArticlePage> getArticles({String query = '', int page = 1}) async {
    final text = _clean(query);
    try {
      final dto = await _dataSource.searchArticles(
        query: text.isEmpty ? _defaultQuery : text,
        page: page,
        pageSize: _pageSize,
      );
      final loaded = page * _pageSize;
      final items = [for (final article in dto.results) article.toModel()];
      await _cacheCatalogPage(text, page, items);
      return ArticlePage(
        items: items,
        hasMore: loaded < dto.total && loaded < _maxResults,
      );
    } on LoadException catch (error) {
      if (!_isOffline(error) || page != 1) rethrow;
      final matchingCache = await _local.readCatalog(text);
      final cached = matchingCache ?? await _local.readCatalog('');
      if (cached == null) rethrow;
      final needle = text.toLowerCase();
      return ArticlePage(
        items: matchingCache != null || needle.isEmpty
            ? cached
            : cached
                  .where((item) => item.title.toLowerCase().contains(needle))
                  .toList(),
        hasMore: false,
        fromCache: true,
      );
    }
  }

  @override
  Future<ArticleModel> getArticle(String id) async {
    try {
      final dto = await _dataSource.getArticle(id);
      final article = dto.toModel();
      await _writeCache(() => _local.saveDetail(article));
      return article;
    } on LoadException catch (error) {
      if (!_isOffline(error)) rethrow;
      final detail = await _local.readDetail(id);
      if (detail != null) return detail;
      final favorites = await _local.readFavorites();
      final favorite = favorites.where((item) => item.id == id).firstOrNull;
      if (favorite != null) return favorite;
      rethrow;
    }
  }

  @override
  Future<List<ArticleModel>> getRelated(ArticleModel article) async {
    final queries = [
      if (article.issn != null) 'issn:"${article.issn}"',
      if (article.keywords.isNotEmpty)
        'bibjson.keywords:"${_clean(article.keywords.first)}"',
    ];
    final pages = await Future.wait([
      for (final query in queries)
        _dataSource.searchArticles(
          query: query,
          page: 1,
          pageSize: _relatedLimit + 1,
        ),
    ]);

    final seen = {article.id};
    final related = <ArticleModel>[];
    for (final page in pages) {
      for (final dto in page.results) {
        if (seen.add(dto.id)) related.add(dto.toModel());
      }
    }
    return related.take(_relatedLimit).toList();
  }

  bool _isOffline(LoadException error) =>
      error is NoConnectionException || error is TimeoutLoadException;

  Future<void> _cacheCatalogPage(
    String query,
    int page,
    List<ArticleModel> items,
  ) {
    _catalogWrite = _catalogWrite.then(
      (_) => _writeCache(() async {
        final previous = page == 1
            ? const <ArticleModel>[]
            : await _local.readCatalog(query) ?? const <ArticleModel>[];
        final merged = {
          for (final item in [...previous, ...items]) item.id: item,
        };
        await _local.saveCatalog(query, merged.values.toList());
      }),
    );
    return _catalogWrite;
  }

  Future<void> _writeCache(Future<void> Function() write) async {
    try {
      await write();
    } on Exception {
      // A storage failure must not discard a successful network response.
    }
  }

  String _clean(String text) {
    return text
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
