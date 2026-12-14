import 'package:json_annotation/json_annotation.dart';

part 'currencies_response.g.dart';

/// Response from the Frankfurter currencies endpoint
@JsonSerializable()
class CurrenciesResponse {
  @JsonKey(name: 'iso_code')
  final String isoCode;

  /// The ISO 4217 numeric code
  @JsonKey(name: 'iso_numeric')
  final String? isoNumeric;

  final String name;

  /// The display symbol, e.g. `RM`
  final String? symbol;

  /// The kind of currency, e.g. `currency`, `crypto`, etc.
  final String type;

  @JsonKey(name: 'start_date')
  final DateTime startDate;

  @JsonKey(name: 'end_date')
  final DateTime endDate;

  const CurrenciesResponse({
    required this.isoCode,
    this.isoNumeric,
    required this.name,
    this.symbol,
    required this.type,
    required this.startDate,
    required this.endDate,
  });

  factory CurrenciesResponse.fromJson(Map<String, dynamic> json) =>
      _$CurrenciesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CurrenciesResponseToJson(this);
}
