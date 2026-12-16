import 'package:json_annotation/json_annotation.dart';

part 'rate_response.g.dart';

@JsonSerializable()
class RateResponse {
  final DateTime date;
  final String base;
  final String quote;

  /// Units of [quote] per 1 [base].
  final double rate;

  const RateResponse({
    required this.date,
    required this.base,
    required this.quote,
    required this.rate,
  });

  factory RateResponse.fromJson(Map<String, dynamic> json) =>
      _$RateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RateResponseToJson(this);
}
