import 'article_model.dart';
import 'export_result.dart';

abstract interface class IFavoritesRepository {
  Future<List<ArticleModel>> readFavorites();
  Future<void> saveFavorites(List<ArticleModel> articles);
  Future<ExportResult> exportFavorites(List<ArticleModel> articles);
}
