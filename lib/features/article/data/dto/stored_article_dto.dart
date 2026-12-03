import 'package:json_annotation/json_annotation.dart';

import '../../domain/article_model.dart';

part 'stored_article_dto.g.dart';

@JsonSerializable(createToJson: true)
class StoredArticleDto {
  const StoredArticleDto({
    required this.id,
    required this.title,
    required this.abstractText,
    required this.authors,
    required this.journalTitle,
    required this.publisher,
    required this.keywords,
    this.issn,
    this.year,
    this.month,
    this.doi,
    this.fullTextUrl,
  });

  final String id;
  final String title;
  final String abstractText;
  final List<String> authors;
  final String journalTitle;
  final String publisher;
  final List<String> keywords;
  final String? issn;
  final int? year;
  final int? month;
  final String? doi;
  final String? fullTextUrl;

  factory StoredArticleDto.fromJson(Map<String, dynamic> json) =>
      _$StoredArticleDtoFromJson(json);

  factory StoredArticleDto.fromModel(ArticleModel article) => StoredArticleDto(
    id: article.id,
    title: article.title,
    abstractText: article.abstractText,
    authors: article.authors,
    journalTitle: article.journalTitle,
    publisher: article.publisher,
    keywords: article.keywords,
    issn: article.issn,
    year: article.year,
    month: article.month,
    doi: article.doi,
    fullTextUrl: article.fullTextUrl,
  );

  Map<String, dynamic> toJson() => _$StoredArticleDtoToJson(this);

  ArticleModel toModel() => ArticleModel(
    id: id,
    title: title,
    abstractText: abstractText,
    authors: authors,
    journalTitle: journalTitle,
    publisher: publisher,
    keywords: keywords,
    issn: issn,
    year: year,
    month: month,
    doi: doi,
    fullTextUrl: fullTextUrl,
  );
}
