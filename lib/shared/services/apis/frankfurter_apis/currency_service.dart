import 'package:chopper/chopper.dart';

import '../../../models/frankfurter_api/currencies/currencies_response.dart';

part 'currency_service.chopper.g.dart';

@ChopperApi(baseUrl: '/v2/currencies')
abstract class CurrencyService extends ChopperService {
  static CurrencyService create([ChopperClient? client]) =>
      _$CurrencyService(client);

  @GET()
  Future<List<CurrenciesResponse>> getCurrencies();
}
