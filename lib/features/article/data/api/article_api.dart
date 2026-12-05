import '../data_sources/i_article_data_source.dart';

import 'package:dio/dio.dart';
import 'package:open_articles_flutter/features/article/data/dto/article_dto.dart';
import 'package:open_articles_flutter/features/article/data/dto/search_page_dto.dart';

class ArticleApi {
  const ArticleApi(this._dio);

  final Dio _dio;

  Future<SearchPageDto> searchArticles({
    required String query,
    ArticleSearchField field = ArticleSearchField.text,
    required int page,
    required int pageSize,
  }) async {
    final json = await _getJson(
      '/search/articles/${Uri.encodeComponent(_searchExpression(query, field))}',
      queryParameters: {'page': page, 'pageSize': pageSize},
    );
    return SearchPageDto.fromJson(json);
  }

  static String _searchExpression(String query, ArticleSearchField field) {
    final text = query.trim();
    final literal = text.replaceAllMapped(
      RegExp(r'[+\-=!(){}\[\]^"~*?:\\/|&<>]'),
      (match) => '\\${match[0]}',
    );
    final quoted = text.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    return switch (field) {
      ArticleSearchField.issn => 'issn:"$quoted"',
      ArticleSearchField.keyword => 'bibjson.keywords:"$quoted"',
      ArticleSearchField.text when text.isEmpty =>
        'bibjson.subject.term:"Electronic computers. Computer science"',
      ArticleSearchField.text when text.startsWith('10.') => 'doi:"$quoted"',
      ArticleSearchField.text => literal,
    };
  }

  Future<ArticleDto> getArticle(String id) async {
    final json = await _getJson('/articles/${Uri.encodeComponent(id)}');
    return ArticleDto.fromJson(json);
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, Object>? queryParameters,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: queryParameters,
    );
    return response.data ?? (throw const FormatException('empty response'));
  }
}
