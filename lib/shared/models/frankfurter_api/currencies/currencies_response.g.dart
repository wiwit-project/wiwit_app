// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currencies_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CurrenciesResponse _$CurrenciesResponseFromJson(Map<String, dynamic> json) =>
    CurrenciesResponse(
      isoCode: json['iso_code'] as String,
      isoNumeric: json['iso_numeric'] as String?,
      name: json['name'] as String,
      symbol: json['symbol'] as String?,
      type: json['type'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
    );

Map<String, dynamic> _$CurrenciesResponseToJson(CurrenciesResponse instance) =>
    <String, dynamic>{
      'iso_code': instance.isoCode,
      'iso_numeric': instance.isoNumeric,
      'name': instance.name,
      'symbol': instance.symbol,
      'type': instance.type,
      'start_date': instance.startDate.toIso8601String(),
      'end_date': instance.endDate.toIso8601String(),
    };
