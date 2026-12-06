import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/components/search_text_field.dart';
import '../../../shared/components/tag_badge.dart';
import '../../../shared/models/wiwit_api/tags/tag_response.dart';
import '../../../shared/providers/chopper_provider.dart';
import '../../../shared/utils/tag_service_utils.dart';

class TransactionTagFilterSheet extends ConsumerStatefulWidget {
  const TransactionTagFilterSheet({super.key, required this.selectedIds});

  final Set<int> selectedIds;

  @override
  ConsumerState<TransactionTagFilterSheet> createState() =>
      _TransactionTagFilterSheetState();
}

class _TransactionTagFilterSheetState
    extends ConsumerState<TransactionTagFilterSheet> {
  final _searchController = TextEditingController();
  late final _selectedIds = {...widget.selectedIds};
  late Future<List<TagResponse>> _tags;
  var _query = '';

  @override
  void initState() {
    super.initState();
    _tags = ref.read(tagServiceProvider).getAllTags();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggle(TagResponse tag) {
    setState(() {
      if (!_selectedIds.remove(tag.id)) _selectedIds.add(tag.id);
    });
  }

  Future<void> _apply() async {
    final tags = await _tags;
    if (!mounted) return;

    final picked = tags.where((tag) => _selectedIds.contains(tag.id)).toList();
    Navigator.pop(context, picked);
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Filter by tags',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, const <TagResponse>[]),
          child: const Text('Clear'),
        ),
        const Gap(4),
        FutureBuilder(
          future: _tags,
          builder: (context, snapshot) => FilledButton(
            onPressed: snapshot.hasData ? _apply : null,
            child: const Text('Apply'),
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: .min,
        children: [
          const Text('Could not load tags.'),
          TextButton(
            onPressed: () => setState(
              () => _tags = ref.read(tagServiceProvider).getAllTags(),
            ),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String text) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        textAlign: .center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildList(List<TagResponse> allTags) {
    if (allTags.isEmpty) return _buildMessage('No tags yet.');

    final tags = allTags
        .where((tag) => tag.name.toLowerCase().contains(_query))
        .toList(growable: false);
    if (tags.isEmpty) return _buildMessage('No tags match "$_query".');

    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: tags.length,
      itemBuilder: (context, index) {
        final tag = tags[index];
        return CheckboxListTile(
          value: _selectedIds.contains(tag.id),
          onChanged: (_) => _toggle(tag),
          contentPadding: EdgeInsets.zero,
          title: Align(
            alignment: .centerLeft,
            child: TagBadge(name: tag.name, color: tag.color),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            _buildHeader(),
            const Gap(16),
            SearchTextField(
              controller: _searchController,
              hintText: 'Search tags',
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
            const Gap(12),
            Flexible(
              child: FutureBuilder<List<TagResponse>>(
                future: _tags,
                builder: (context, snapshot) {
                  if (snapshot.hasError) return _buildError();

                  final tags = snapshot.data;
                  if (tags == null) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  return _buildList(tags);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
