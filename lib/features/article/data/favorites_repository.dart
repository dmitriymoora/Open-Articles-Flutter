import 'package:flutter/services.dart';

import '../../../common/export/export_file.dart';
import '../domain/article_model.dart';
import '../domain/export_result.dart';
import '../domain/i_favorites_repository.dart';
import 'data_sources/local_article_data_source.dart';

class FavoritesRepository implements IFavoritesRepository {
  const FavoritesRepository(this._local);
  final LocalArticleDataSource _local;

  @override
  Future<List<ArticleModel>> readFavorites() => _local.readFavorites();

  @override
  Future<void> saveFavorites(List<ArticleModel> articles) =>
      _local.saveFavorites(articles);

  @override
  Future<ExportResult> exportFavorites(List<ArticleModel> articles) async {
    try {
      return await exportFile(
        'open-articles-favorites.json',
        encodeArticles(articles),
      );
    } on MissingPluginException {
      return const ExportUnsupported();
    } on UnsupportedError {
      return const ExportUnsupported();
    } catch (_) {
      return const ExportFailed();
    }
  }
}
