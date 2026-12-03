import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/export/export_file.dart';
import '../../data/data_sources/local_article_data_source.dart';
import '../../domain/article_model.dart';

class FavoritesCubit extends Cubit<List<ArticleModel>> {
  FavoritesCubit(this._local, List<ArticleModel> initial)
    : super(List.unmodifiable(initial));

  final LocalArticleDataSource _local;
  Future<void> _pending = Future.value();

  Future<void> toggle(ArticleModel article) {
    final operation = _pending.then((_) async {
      final next = state.any((item) => item.id == article.id)
          ? state.where((item) => item.id != article.id).toList()
          : [...state, article];
      await _local.saveFavorites(next);
      if (!isClosed) emit(List.unmodifiable(next));
    });
    _pending = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<String> export() =>
      exportFile('open-articles-favorites.json', encodeArticles(state));
}
