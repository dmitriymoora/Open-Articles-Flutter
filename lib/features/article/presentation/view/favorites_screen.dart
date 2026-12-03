import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_articles_flutter/l10n/app_localizations.dart';

import '../../domain/article_model.dart';
import '../bloc/favorites_cubit.dart';
import 'widgets/article_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FavoritesCubit, List<ArticleModel>>(
      builder: (context, articles) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.tonalIcon(
              onPressed: () => _export(context),
              icon: const Icon(Icons.download),
              label: Text(l10n.exportFavorites),
            ),
          ),
          Expanded(
            child: articles.isEmpty
                ? Center(child: Text(l10n.noFavorites))
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: articles.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) =>
                        ArticleCard(article: articles[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      final destination = await context.read<FavoritesCubit>().export();
      message = l10n.exportSuccess(destination);
    } catch (_) {
      message = l10n.exportFailure;
    }
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
