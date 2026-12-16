import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../constants.dart';
import '../utils/format_utils.dart';
import 'storage_provider.dart';

part 'currency_display_provider.g.dart';

/// Settings to choose display currency value.
@Riverpod(keepAlive: true)
class CurrencyDisplayNotifier extends _$CurrencyDisplayNotifier {
  @override
  Future<CurrencyDisplay> build() async {
    final stored = await ref
        .watch(preferencesProvider)
        .getString(kStoreCurrencyDisplay);

    return CurrencyDisplay.values.asNameMap()[stored] ?? .symbol;
  }

  Future<void> setDisplay(CurrencyDisplay display) async {
    if (state.value == display) return;

    state = AsyncData(display);

    await ref
        .read(preferencesProvider)
        .setString(kStoreCurrencyDisplay, display.name);
  }
}
