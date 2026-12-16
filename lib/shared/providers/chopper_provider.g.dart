// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chopper_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single client every API service talks through.

@ProviderFor(chopperClient)
final chopperClientProvider = ChopperClientProvider._();

/// The single client every API service talks through.

final class ChopperClientProvider
    extends $FunctionalProvider<ChopperClient, ChopperClient, ChopperClient>
    with $Provider<ChopperClient> {
  /// The single client every API service talks through.
  ChopperClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'chopperClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chopperClientHash();

  @$internal
  @override
  $ProviderElement<ChopperClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChopperClient create(Ref ref) {
    return chopperClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChopperClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChopperClient>(value),
    );
  }
}

String _$chopperClientHash() => r'19070add673e14feae24544a6158f9c808843061';

@ProviderFor(authService)
final authServiceProvider = AuthServiceProvider._();

final class AuthServiceProvider
    extends $FunctionalProvider<AuthService, AuthService, AuthService>
    with $Provider<AuthService> {
  AuthServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'authServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authServiceHash();

  @$internal
  @override
  $ProviderElement<AuthService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthService create(Ref ref) {
    return authService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthService>(value),
    );
  }
}

String _$authServiceHash() => r'b6c48e48d9487d892c0d1fec1e4c92f1a7d212cb';

@ProviderFor(analyticsService)
final analyticsServiceProvider = AnalyticsServiceProvider._();

final class AnalyticsServiceProvider
    extends
        $FunctionalProvider<
          AnalyticsService,
          AnalyticsService,
          AnalyticsService
        >
    with $Provider<AnalyticsService> {
  AnalyticsServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'analyticsServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyticsServiceHash();

  @$internal
  @override
  $ProviderElement<AnalyticsService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AnalyticsService create(Ref ref) {
    return analyticsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnalyticsService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AnalyticsService>(value),
    );
  }
}

String _$analyticsServiceHash() => r'096e2c6cc13412bfdb7878d79da8afae9962b8a2';

@ProviderFor(categoryService)
final categoryServiceProvider = CategoryServiceProvider._();

final class CategoryServiceProvider
    extends
        $FunctionalProvider<CategoryService, CategoryService, CategoryService>
    with $Provider<CategoryService> {
  CategoryServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'categoryServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoryServiceHash();

  @$internal
  @override
  $ProviderElement<CategoryService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CategoryService create(Ref ref) {
    return categoryService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CategoryService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CategoryService>(value),
    );
  }
}

String _$categoryServiceHash() => r'0f30b97b69cec31de8f8ff6d1aeebeb897bf3c93';

@ProviderFor(tagService)
final tagServiceProvider = TagServiceProvider._();

final class TagServiceProvider
    extends $FunctionalProvider<TagService, TagService, TagService>
    with $Provider<TagService> {
  TagServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'tagServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tagServiceHash();

  @$internal
  @override
  $ProviderElement<TagService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TagService create(Ref ref) {
    return tagService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TagService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TagService>(value),
    );
  }
}

String _$tagServiceHash() => r'9dc9533ed99a89e51cb6ad25715337c043f94039';

@ProviderFor(transactionService)
final transactionServiceProvider = TransactionServiceProvider._();

final class TransactionServiceProvider
    extends
        $FunctionalProvider<
          TransactionService,
          TransactionService,
          TransactionService
        >
    with $Provider<TransactionService> {
  TransactionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'transactionServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionServiceHash();

  @$internal
  @override
  $ProviderElement<TransactionService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TransactionService create(Ref ref) {
    return transactionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionService>(value),
    );
  }
}

String _$transactionServiceHash() =>
    r'9fc521e183ce4fcdcab5e9d5924a1f9ca4c44e59';

@ProviderFor(profileService)
final profileServiceProvider = ProfileServiceProvider._();

final class ProfileServiceProvider
    extends $FunctionalProvider<ProfileService, ProfileService, ProfileService>
    with $Provider<ProfileService> {
  ProfileServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'profileServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileServiceHash();

  @$internal
  @override
  $ProviderElement<ProfileService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProfileService create(Ref ref) {
    return profileService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileService>(value),
    );
  }
}

String _$profileServiceHash() => r'8d24f3b9093f56c157ef5516b675e70b2c360174';

@ProviderFor(instanceService)
final instanceServiceProvider = InstanceServiceProvider._();

final class InstanceServiceProvider
    extends
        $FunctionalProvider<InstanceService, InstanceService, InstanceService>
    with $Provider<InstanceService> {
  InstanceServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'instanceServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$instanceServiceHash();

  @$internal
  @override
  $ProviderElement<InstanceService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InstanceService create(Ref ref) {
    return instanceService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InstanceService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InstanceService>(value),
    );
  }
}

String _$instanceServiceHash() => r'f0dffc25855b2e073db30364fb5f604a7019c735';

@ProviderFor(frankfurterChopperClient)
final frankfurterChopperClientProvider = FrankfurterChopperClientProvider._();

final class FrankfurterChopperClientProvider
    extends $FunctionalProvider<ChopperClient, ChopperClient, ChopperClient>
    with $Provider<ChopperClient> {
  FrankfurterChopperClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'frankfurterChopperClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$frankfurterChopperClientHash();

  @$internal
  @override
  $ProviderElement<ChopperClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChopperClient create(Ref ref) {
    return frankfurterChopperClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChopperClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChopperClient>(value),
    );
  }
}

String _$frankfurterChopperClientHash() =>
    r'a0429f2a9e3bad0ff3dc945a1a15b15eec19647b';

@ProviderFor(currencyService)
final currencyServiceProvider = CurrencyServiceProvider._();

final class CurrencyServiceProvider
    extends
        $FunctionalProvider<CurrencyService, CurrencyService, CurrencyService>
    with $Provider<CurrencyService> {
  CurrencyServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currencyServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currencyServiceHash();

  @$internal
  @override
  $ProviderElement<CurrencyService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CurrencyService create(Ref ref) {
    return currencyService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CurrencyService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CurrencyService>(value),
    );
  }
}

String _$currencyServiceHash() => r'5d3bb583e0571ed17f22aec6c0c6e8730148a413';

@ProviderFor(rateService)
final rateServiceProvider = RateServiceProvider._();

final class RateServiceProvider
    extends $FunctionalProvider<RateService, RateService, RateService>
    with $Provider<RateService> {
  RateServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rateServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rateServiceHash();

  @$internal
  @override
  $ProviderElement<RateService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RateService create(Ref ref) {
    return rateService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RateService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RateService>(value),
    );
  }
}

String _$rateServiceHash() => r'9633928893a08ded82599e12414bfbb81487e5bc';
