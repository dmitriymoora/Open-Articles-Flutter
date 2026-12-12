import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_articles_flutter/features/article/data/api/article_api.dart';
import 'package:open_articles_flutter/features/article/data/data_sources/i_article_data_source.dart';

void main() {
  late ArticleApi api;
  late Uri request;

  setUp(() {
    final dio = Dio(BaseOptions(baseUrl: 'https://doaj.org/api'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options.uri;
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'total': 0, 'page': 1, 'pageSize': 20, 'results': []},
            ),
          );
        },
      ),
    );
    api = ArticleApi(dio);
  });

  test(
    'DOI stays intact in a field query and in a single URL segment',
    () async {
      await api.searchArticles(
        query: ' 10.1038/s41598-024-73898-4 ',
        page: 1,
        pageSize: 20,
      );
      expect(request.pathSegments, [
        'api',
        'search',
        'articles',
        'doi:"10.1038/s41598-024-73898-4"',
      ]);
    },
  );

  test('plain text keeps escaped punctuation', () async {
    await api.searchArticles(query: 'C++ (a:b)', page: 2, pageSize: 20);
    expect(request.pathSegments.last, r'C\+\+ \(a\:b\)');
    expect(request.queryParameters['page'], '2');
  });

  test('related keyword stays inside its quoted field value', () async {
    await api.searchArticles(
      query: 'a"b',
      field: ArticleSearchField.keyword,
      page: 1,
      pageSize: 7,
    );
    expect(request.pathSegments.last, r'bibjson.keywords:"a\"b"');
  });
}
