import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/export_result.dart';
import '../../domain/i_favorites_repository.dart';
import '../../domain/article_model.dart';

class FavoritesCubit extends Cubit<List<ArticleModel>> {
  FavoritesCubit(this._repository, List<ArticleModel> initial)
    : super(List.unmodifiable(initial));

  final IFavoritesRepository _repository;
  Future<void> _pending = Future.value();

  Future<void> toggle(ArticleModel article) {
    final operation = _pending.then((_) async {
      final next = state.any((item) => item.id == article.id)
          ? state.where((item) => item.id != article.id).toList()
          : [...state, article];
      await _repository.saveFavorites(next);
      if (!isClosed) emit(List.unmodifiable(next));
    });
    _pending = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<ExportResult> export() async {
    await _pending;
    return _repository.exportFavorites(state);
  }
}
