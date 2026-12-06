import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/components/header_text.dart';
import '../../shared/models/wiwit_api/categories/category_response.dart';
import '../../shared/models/wiwit_api/tags/tag_response.dart';
import '../../shared/models/wiwit_api/transactions/transaction_response.dart';
import '../../shared/providers/chopper_provider.dart';
import '../../shared/utils/format_utils.dart';
import '../home/components/transaction_detail_sheet.dart';
import '../home/components/transaction_form_sheet.dart';
import '../home/components/transaction_tile.dart';
import 'components/transaction_category_filter_sheet.dart';
import 'components/transaction_date_filter_sheet.dart';
import 'components/transaction_tag_filter_sheet.dart';
import 'date_range_preset.dart';
import 'transactions_controller.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  late final TransactionsController _transactions;
  CategoryResponse? _category;
  var _tags = const <TagResponse>[];
  DateRangePreset? _datePreset;
  DateTimeRange? _customDateRange;
  var _isSearching = false;

  bool get _hasDateFilter => _datePreset != null || _customDateRange != null;

  bool get _hasTagFilter => _tags.isNotEmpty;

  bool get _hasApiFilters =>
      _category != null || _hasTagFilter || _hasDateFilter;

  bool get _hasActiveFilters =>
      _isSearching || _transactions.isSearching || _hasApiFilters;

  @override
  void initState() {
    super.initState();
    _transactions = TransactionsController(
      ref.read(transactionServiceProvider),
    );
    _scrollController.addListener(_loadNearEnd);
    _transactions.refresh();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _transactions.dispose();
    super.dispose();
  }

  void _loadNearEnd() {
    if (!mounted ||
        !_scrollController.hasClients ||
        _transactions.error != null) {
      return;
    }
    if (_scrollController.position.extentAfter < 300) {
      _transactions.loadNextPage();
    }
  }

  Future<void> _reload({bool keepVisible = false}) {
    return _transactions.setFilters(
      categoryId: _category?.id,
      tagIds: _tags.map((tag) => tag.id).toList(growable: false),
      dateRange: _datePreset?.range(DateTime.now()) ?? _customDateRange,
      keepVisible: keepVisible,
    );
  }

  Future<void> _applyFilters() {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    return _reload();
  }

  void _clearDateFilter() {
    setState(() {
      _datePreset = null;
      _customDateRange = null;
    });
    _applyFilters();
  }

  void _clearTagFilter() {
    setState(() => _tags = const []);
    _applyFilters();
  }

  void _search(String query) {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _transactions.search(query);
  }

  void _clearSearch() {
    _searchController.clear();
    _search('');
  }

  void _resetFilters() {
    final hadApiFilters = _hasApiFilters;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSearching = false;
      _category = null;
      _tags = const [];
      _datePreset = null;
      _customDateRange = null;
    });
    _clearSearch();
    if (hadApiFilters) _applyFilters();
  }

  void _handleBack() {
    if (_hasActiveFilters) {
      _resetFilters();
    } else {
      Navigator.maybePop(context);
    }
  }

  Widget _buildHeader() {
    if (_isSearching) {
      return Row(
        children: [
          IconButton(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Reset filters',
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textCapitalization: .sentences,
              textInputAction: .search,
              onChanged: _search,
              decoration: const InputDecoration(
                hintText: 'Search transactions',
                border: InputBorder.none,
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, child) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close),
                    tooltip: 'Clear search',
                  ),
          ),
        ],
      );
    }

    return Row(
      children: [
        IconButton(
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back),
          tooltip: _hasActiveFilters ? 'Reset filters' : 'Back',
        ),
        const SizedBox(width: 4),
        const Expanded(child: AppBarText('Transactions')),
        IconButton(
          onPressed: () => setState(() => _isSearching = true),
          icon: const Icon(Icons.search),
          tooltip: 'Search',
        ),
      ],
    );
  }

  Future<void> _chooseCategory() async {
    final result = await showModalBottomSheet<({CategoryResponse? category})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      builder: (_) => TransactionCategoryFilterSheet(selectedId: _category?.id),
    );
    if (!mounted || result == null) return;
    setState(() => _category = result.category);
    await _applyFilters();
  }

  Future<void> _chooseTags() async {
    final result = await showModalBottomSheet<List<TagResponse>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      builder: (_) => TransactionTagFilterSheet(
        selectedIds: _tags.map((tag) => tag.id).toSet(),
      ),
    );
    if (!mounted || result == null) return;
    setState(() => _tags = result);
    await _applyFilters();
  }

  Future<void> _chooseDates() async {
    final result = await showModalBottomSheet<TransactionDateFilterResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TransactionDateFilterSheet(
        selectedPreset: _datePreset,
        hasCustomRange: _customDateRange != null,
      ),
    );
    if (!mounted || result == null) return;
    if (result.isCustom) return _chooseCustomDates();
    final preset = result.preset;
    if (preset == null) return _clearDateFilter();
    setState(() {
      _datePreset = preset;
      _customDateRange = null;
    });
    await _applyFilters();
  }

  Future<void> _chooseCustomDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 10, 12, 31),
      initialDateRange: _datePreset?.range(now) ?? _customDateRange,
      helpText: 'Filter by transaction date',
    );
    if (!mounted || range == null) return;
    setState(() {
      _datePreset = null;
      _customDateRange = range;
    });
    await _applyFilters();
  }

  Future<void> _showDetail(TransactionResponse transaction) async {
    final result = await showModalBottomSheet<TransactionDetailResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => TransactionDetailSheet(transaction: transaction),
    );
    if (!mounted || result == null) return;
    switch (result) {
      case .deleted:
        await _reload();
      case .edit:
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: false,
          enableDrag: false,
          builder: (_) =>
              TransactionFormSheet(transaction: transaction, onSaved: _reload),
        );
    }
  }

  String get _tagFilterLabel => switch (_tags) {
    [] => 'All tags',
    [final tag] => tag.name,
    _ => '${_tags.length} tags',
  };

  String get _dateFilterLabel {
    if (_datePreset case final preset?) return preset.label;
    if (_customDateRange case final range?) {
      return '${formatDate(range.start)} – ${formatDate(range.end)}';
    }
    return 'All dates';
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: .horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        spacing: 8,
        children: [
          InputChip(
            showCheckmark: false,
            avatar: Icon(
              _category != null ? Icons.label : Icons.label_outline,
              size: 18,
            ),
            label: Text(_category?.name ?? 'All categories'),
            selected: _category != null,
            onPressed: _chooseCategory,
            onDeleted: _category == null
                ? null
                : () {
                    setState(() => _category = null);
                    _applyFilters();
                  },
            deleteButtonTooltipMessage: 'Clear category filter',
          ),
          InputChip(
            showCheckmark: false,
            avatar: Icon(
              _hasTagFilter ? Icons.sell : Icons.sell_outlined,
              size: 18,
            ),
            label: Text(_tagFilterLabel),
            selected: _hasTagFilter,
            onPressed: _chooseTags,
            onDeleted: _hasTagFilter ? _clearTagFilter : null,
            deleteButtonTooltipMessage: 'Clear tag filter',
          ),
          InputChip(
            showCheckmark: false,
            avatar: Icon(
              _hasDateFilter ? Icons.date_range : Icons.date_range_outlined,
              size: 18,
            ),
            label: Text(_dateFilterLabel),
            selected: _hasDateFilter,
            onPressed: _chooseDates,
            onDeleted: _hasDateFilter ? _clearDateFilter : null,
            deleteButtonTooltipMessage: 'Clear date filter',
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(bool isEmpty) {
    if (_transactions.isRefreshing) return const SizedBox.shrink();
    final error = _transactions.error;
    if (error != null) {
      return Column(
        children: [
          Text(error, textAlign: .center),
          TextButton.icon(
            onPressed: _transactions.loadNextPage,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }
    if (_transactions.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_transactions.hasMore) {
      return TextButton(
        onPressed: _transactions.loadNextPage,
        child: const Text('Load more'),
      );
    }
    if (isEmpty) {
      return Text(
        _transactions.isSearching || _hasApiFilters
            ? 'No transactions match your filters.'
            : 'No transactions yet.',
        textAlign: .center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildList() {
    // TODO: Simplify this when the API support sorting
    final transactions = _transactions.visibleTransactions
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
    // Fill a short viewport after each page or search update. This also keeps
    // paging when a local search has no matches in the pages loaded so far.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadNearEnd());
    return RefreshIndicator(
      onRefresh: () => _reload(keepVisible: true),
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: .onDrag,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: transactions.length + 1,
        itemBuilder: (context, index) {
          if (index == transactions.length) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: _buildFooter(transactions.isEmpty),
            );
          }
          final transaction = transactions[index];
          final date = transaction.transactionDate;
          final previousDate = index == 0
              ? null
              : transactions[index - 1].transactionDate;
          final startsMonth =
              previousDate == null ||
              date.year != previousDate.year ||
              date.month != previousDate.month;
          return Column(
            key: ValueKey(transaction.id),
            crossAxisAlignment: .stretch,
            children: [
              if (startsMonth)
                Padding(
                  padding: EdgeInsets.fromLTRB(4, index == 0 ? 8 : 24, 4, 8),
                  child: Semantics(
                    header: true,
                    child: Text(
                      formatMonthYear(date),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              TransactionTile(
                transaction: transaction,
                onTap: () => _showDetail(transaction),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasActiveFilters,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _hasActiveFilters) _resetFilters();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _buildHeader(),
              ),
              _buildFilters(),
              Expanded(
                child: ListenableBuilder(
                  listenable: _transactions,
                  builder: (context, child) => _buildList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
