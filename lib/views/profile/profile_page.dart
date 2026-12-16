import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/components/header_text.dart';
import '../../shared/components/profile_avatar_widget.dart';
import '../../shared/constants.dart';
import '../../shared/models/currency.dart';
import '../../shared/models/wiwit_api/problem_details.dart';
import '../../shared/models/wiwit_api/profile/profile_response.dart';
import '../../shared/providers/user_profile_provider.dart';
import 'components/settings_section_card.dart';
import 'components/settings_section_label.dart';

/// Shows the user's profile details.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key, required this.initialProfile});

  final ProfileResponse initialProfile;

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late ProfileResponse _profile = widget.initialProfile;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    ProfileResponse? profile;
    String? error;
    try {
      profile = await ref.read(userProfileProvider.notifier).refresh();
    } on ProblemDetails catch (e) {
      error = e.detail;
    } catch (e) {
      error = '$e';
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (profile != null) _profile = profile;
      _errorMessage = profile == null
          ? (error ?? 'Could not load your profile.')
          : null;
    });
  }

  String _getCurrencyName(String isoCode) {
    final currency = Currency.fromIsoCode(isoCode);
    if (currency == null) return isoCode;

    return currency.currencyName;
  }

  Widget _buildHeader() {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Hero(
          tag: kProfilePictureHeroTag,
          child: ProfileAvatarWidget(profileDetail: _profile, radius: 44),
        ),
        const Gap(12),
        Text(
          _profile.name,
          textAlign: .center,
          style: textTheme.titleLarge?.copyWith(fontWeight: .w600),
        ),
        Text(
          _profile.email,
          textAlign: .center,
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildDetails() {
    final colorScheme = Theme.of(context).colorScheme;
    final currencyCode = _profile.currency;

    final rows = <Widget>[
      _DetailRow(label: 'Name', value: _profile.name),
      _DetailRow(label: 'Email', value: _profile.email),
      _DetailRow(
        label: 'Default currency',
        value: currencyCode,
        caption: _getCurrencyName(currencyCode),
      ),
    ];

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Row(
          children: [
            const SettingsSectionLabel('Account'),
            const Gap(8),
            AnimatedOpacity(
              opacity: _isLoading ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: const CupertinoActivityIndicator(radius: 7),
            ),
          ],
        ),
        const Gap(8),
        SettingsSectionCard(
          child: Column(
            children: [
              for (var index = 0; index < rows.length; index++) ...[
                if (index > 0)
                  Divider(
                    height: 1,
                    indent: 18,
                    endIndent: 18,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.2),
                  ),
                rows[index],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorCard() {
    return SettingsSectionCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              _errorMessage!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(12),
            Align(
              alignment: .centerRight,
              child: TextButton.icon(
                onPressed: _loadProfile,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try again'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back',
                  ),
                  const Gap(4),
                  const AppBarText('Profile'),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      _buildHeader(),
                      const Gap(24),
                      if (_errorMessage != null) ...[
                        _buildErrorCard(),
                        const Gap(12),
                      ],
                      _buildDetails(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.caption});

  final String label;
  final String value;

  /// Optional smaller text under [value].
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: .end,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: .ellipsis,
                  textAlign: .right,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                if (caption != null && caption != value)
                  Text(
                    caption!,
                    maxLines: 1,
                    overflow: .ellipsis,
                    textAlign: .right,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
