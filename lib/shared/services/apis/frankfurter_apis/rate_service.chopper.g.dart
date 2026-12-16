// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'rate_service.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$RateService extends RateService {
  _$RateService([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = RateService;

  @override
  Future<RateResponse> getRate(
    String base,
    String quote, {
    DateTime? date,
  }) async {
    final Uri $url = Uri.parse('/v2/rate/${base}/${quote}');
    final Map<String, dynamic> $params = <String, dynamic>{'date': date};
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
      dateFormat: DateFormat.date,
    );
    final Response<RateResponse> $response = await client
        .send<RateResponse, RateResponse>($request);
    return $response.bodyOrThrow;
  }
}
