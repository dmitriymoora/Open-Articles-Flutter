import 'package:open_articles_flutter/features/article/data/data_sources/i_article_data_source.dart';
import 'package:open_articles_flutter/features/article/data/mappers/article_mapper.dart';
import 'package:open_articles_flutter/features/article/domain/article_model.dart';
import 'package:open_articles_flutter/features/article/domain/article_page.dart';
import 'package:open_articles_flutter/features/article/domain/i_article_repository.dart';

class ArticleRepository implements IArticleRepository {
  ArticleRepository(this._dataSource);

  final IArticleDataSource _dataSource;

  static const int _pageSize = 20;
  static const int _relatedLimit = 6;

  static const int _maxResults = 1000;

  @override
  Future<ArticlePage> getArticles({String query = '', int page = 1}) async {
    final dto = await _dataSource.searchArticles(
      query: query,
      page: page,
      pageSize: _pageSize,
    );
    final loaded = page * _pageSize;
    return ArticlePage(
      items: [for (final article in dto.results) article.toModel()],
      hasMore: loaded < dto.total && loaded < _maxResults,
    );
  }

  @override
  Future<ArticleModel> getArticle(String id) async {
    final dto = await _dataSource.getArticle(id);
    return dto.toModel();
  }

  @override
  Future<List<ArticleModel>> getRelated(ArticleModel article) async {
    final pages = await Future.wait([
      if (article.issn case final issn?)
        _dataSource.searchArticles(
          query: issn,
          field: ArticleSearchField.issn,
          page: 1,
          pageSize: _relatedLimit + 1,
        ),
      if (article.keywords.isNotEmpty)
        _dataSource.searchArticles(
          query: article.keywords.first,
          field: ArticleSearchField.keyword,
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
}
