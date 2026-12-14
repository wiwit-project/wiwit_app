// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rate_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RateResponse _$RateResponseFromJson(Map<String, dynamic> json) => RateResponse(
  date: DateTime.parse(json['date'] as String),
  base: json['base'] as String,
  quote: json['quote'] as String,
  rate: (json['rate'] as num).toDouble(),
);

Map<String, dynamic> _$RateResponseToJson(RateResponse instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'base': instance.base,
      'quote': instance.quote,
      'rate': instance.rate,
    };
