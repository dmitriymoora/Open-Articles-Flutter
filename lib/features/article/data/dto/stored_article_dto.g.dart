// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_article_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredArticleDto _$StoredArticleDtoFromJson(Map<String, dynamic> json) =>
    StoredArticleDto(
      id: json['id'] as String,
      title: json['title'] as String,
      abstractText: json['abstractText'] as String,
      authors: (json['authors'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      journalTitle: json['journalTitle'] as String,
      publisher: json['publisher'] as String,
      keywords: (json['keywords'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      issn: json['issn'] as String?,
      year: (json['year'] as num?)?.toInt(),
      month: (json['month'] as num?)?.toInt(),
      doi: json['doi'] as String?,
      fullTextUrl: json['fullTextUrl'] as String?,
    );

Map<String, dynamic> _$StoredArticleDtoToJson(StoredArticleDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'abstractText': instance.abstractText,
      'authors': instance.authors,
      'journalTitle': instance.journalTitle,
      'publisher': instance.publisher,
      'keywords': instance.keywords,
      'issn': instance.issn,
      'year': instance.year,
      'month': instance.month,
      'doi': instance.doi,
      'fullTextUrl': instance.fullTextUrl,
    };
