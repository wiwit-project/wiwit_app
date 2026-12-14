import 'package:chopper/chopper.dart';

import '../../../models/frankfurter_api/rates/rate_response.dart';

part 'rate_service.chopper.g.dart';

@ChopperApi(baseUrl: '/v2/rate')
abstract class RateService extends ChopperService {
  static RateService create([ChopperClient? client]) => _$RateService(client);

  /// The rate from [base] to [quote] on [date], or the latest when [date] is
  /// omitted.
  @GET(path: '/{base}/{quote}', dateFormat: .date)
  Future<RateResponse> getRate(
    @Path() String base,
    @Path() String quote, {
    @Query() DateTime? date,
  });
}
