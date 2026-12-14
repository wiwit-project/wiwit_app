import 'dart:async';
import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../constants.dart';
import '../models/wiwit_api/profile/profile_response.dart';
import 'auth_provider.dart';
import 'chopper_provider.dart';
import 'storage_provider.dart';

part 'user_profile_provider.g.dart';

/// The user's profile. Cached locally.
///
/// Rebuilds when the token changes, so signing out clears the cache.
@Riverpod(keepAlive: true)
class UserProfile extends _$UserProfile {
  @override
  Future<ProfileResponse?> build() async {
    final token = await ref.watch(authTokenProvider.future);
    final preferences = ref.read(preferencesProvider);

    if (token == null || token.isEmpty) {
      await preferences.remove(kStoreProfile);
      return null;
    }

    final cached = _decode(await preferences.getString(kStoreProfile));
    if (cached == null) return _fetch();

    unawaited(refresh().then((_) {}, onError: (_) {}));
    return cached;
  }

  /// Fetches the latest profile and caches it.
  Future<ProfileResponse> refresh() async {
    final profile = await _fetch();
    if (ref.mounted) state = AsyncData(profile);
    return profile;
  }

  Future<ProfileResponse> _fetch() async {
    final profile = await ref.read(profileServiceProvider).getProfile();
    if (ref.mounted) {
      await ref
          .read(preferencesProvider)
          .setString(kStoreProfile, jsonEncode(profile.toJson()));
    }
    return profile;
  }

  ProfileResponse? _decode(String? raw) {
    if (raw == null) return null;
    try {
      return ProfileResponse.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

/// The currency code of the user's base currency.
@Riverpod(keepAlive: true)
String? baseCurrency(Ref ref) => ref.watch(userProfileProvider).value?.currency;
