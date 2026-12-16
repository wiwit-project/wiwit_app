// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's profile. Cached locally.
///
/// Rebuilds when the token changes, so signing out clears the cache.

@ProviderFor(UserProfile)
final userProfileProvider = UserProfileProvider._();

/// The user's profile. Cached locally.
///
/// Rebuilds when the token changes, so signing out clears the cache.
final class UserProfileProvider
    extends $AsyncNotifierProvider<UserProfile, ProfileResponse?> {
  /// The user's profile. Cached locally.
  ///
  /// Rebuilds when the token changes, so signing out clears the cache.
  UserProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userProfileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userProfileHash();

  @$internal
  @override
  UserProfile create() => UserProfile();
}

String _$userProfileHash() => r'90dc5d26bcc88586da470bd9b4e381df0dd7c023';

/// The user's profile. Cached locally.
///
/// Rebuilds when the token changes, so signing out clears the cache.

abstract class _$UserProfile extends $AsyncNotifier<ProfileResponse?> {
  FutureOr<ProfileResponse?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ProfileResponse?>, ProfileResponse?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProfileResponse?>, ProfileResponse?>,
              AsyncValue<ProfileResponse?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The currency code of the user's base currency.

@ProviderFor(baseCurrency)
final baseCurrencyProvider = BaseCurrencyProvider._();

/// The currency code of the user's base currency.

final class BaseCurrencyProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The currency code of the user's base currency.
  BaseCurrencyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'baseCurrencyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$baseCurrencyHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return baseCurrency(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$baseCurrencyHash() => r'c19f50d50ba4bad05a56d36283ef87e6d0eb1c68';
