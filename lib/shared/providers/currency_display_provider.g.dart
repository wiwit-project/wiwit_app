// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency_display_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Settings to choose display currency value.

@ProviderFor(CurrencyDisplayNotifier)
final currencyDisplayProvider = CurrencyDisplayNotifierProvider._();

/// Settings to choose display currency value.
final class CurrencyDisplayNotifierProvider
    extends $AsyncNotifierProvider<CurrencyDisplayNotifier, CurrencyDisplay> {
  /// Settings to choose display currency value.
  CurrencyDisplayNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currencyDisplayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currencyDisplayNotifierHash();

  @$internal
  @override
  CurrencyDisplayNotifier create() => CurrencyDisplayNotifier();
}

String _$currencyDisplayNotifierHash() =>
    r'b067c7b867e1f88ef3c59929a0a88362edcf21fd';

/// Settings to choose display currency value.

abstract class _$CurrencyDisplayNotifier
    extends $AsyncNotifier<CurrencyDisplay> {
  FutureOr<CurrencyDisplay> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<CurrencyDisplay>, CurrencyDisplay>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<CurrencyDisplay>, CurrencyDisplay>,
              AsyncValue<CurrencyDisplay>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
