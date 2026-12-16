import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../shared/components/confirm_dialog.dart';
import '../../shared/components/header_text.dart';
import '../../shared/models/wiwit_api/categories/category_response.dart';
import '../../shared/models/wiwit_api/enums.dart';
import '../../shared/models/wiwit_api/problem_details.dart';
import '../../shared/models/wiwit_api/tags/tag_response.dart';
import '../../shared/models/wiwit_api/transactions/add_transaction_request.dart';
import '../../shared/models/wiwit_api/transactions/transaction_response.dart';
import '../../shared/providers/chopper_provider.dart';
import '../../shared/providers/currency_display_provider.dart';
import '../../shared/providers/user_profile_provider.dart';
import '../../shared/utils/tag_service_utils.dart';
import '../../shared/utils/format_utils.dart';
import '../../shared/utils/tag_color_utils.dart';
import '../home/components/category_picker_sheet.dart';
import '../home/components/section_label.dart';
import '../home/components/tag_picker_sheet.dart';
import 'components/currency_picker_sheet.dart';

/// Opens the create/edit transaction page.
Future<void> showTransactionFormPage({
  required BuildContext context,
  required VoidCallback onSaved,
  TransactionResponse? transaction,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) =>
          TransactionFormPage(transaction: transaction, onSaved: onSaved),
    ),
  );
}

/// The UI for adding or editing a [transaction] record
class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({
    super.key,
    required this.onSaved,
    this.transaction,
  });

  final VoidCallback onSaved;

  /// The record being edited, or null when adding a new one.
  final TransactionResponse? transaction;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  /// How many top categories to show
  static const _topCategoryCount = 3;

  static const _topTagCount = 3;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _rateController = TextEditingController();
  final FocusNode _notesFieldFocusNode = FocusNode();
  late final DateTime _today;
  late final int _initialAmountInCents;
  late final DateTime _initialDate;
  late DateTime _date;
  var _type = TransactionType.expense;
  int? _categoryId;
  var _categories = <CategoryResponse>[];
  var _isLoadingCategories = true;
  late final Set<int> _initialTagIds;
  late Set<int> _tagIds;
  var _tags = <TagResponse>[];
  var _isLoadingTags = true;
  var _showNotes = false;
  var _isSaving = false;

  /// The currency the amount is typed in. Null means the base currency.
  late final String? _initialCurrency;
  String? _currency;
  var _showRate = false;
  var _isLoadingRate = false;
  String? _rateError;
  DateTime? _rateDate;
  var _rateRequest = 0;

  bool get _isEditing => widget.transaction != null;

  String? get _selectedCurrency => _currency ?? ref.read(baseCurrencyProvider);

  bool get _isForeign {
    final currency = _currency;
    return currency != null && currency != ref.read(baseCurrencyProvider);
  }

  double? get _rate => double.tryParse(_rateController.text.trim());

  /// The amount in the base currency, when the rate is known.
  int? get _convertedCents {
    final rate = _rate;
    if (rate == null || rate <= 0) return null;
    return (_amountInCents * rate).round();
  }

  @override
  void initState() {
    super.initState();
    _today = DateUtils.dateOnly(DateTime.now());
    _loadCategories();
    _loadTags();

    final transaction = widget.transaction;
    _initialTagIds = {...?transaction?.tags.map((tag) => tag.id)};
    _tagIds = {..._initialTagIds};
    final originalAmount = transaction?.originalAmount;
    final hasOriginal =
        transaction?.originalCurrency != null && originalAmount != null;
    _initialCurrency = hasOriginal
        ? transaction?.originalCurrency
        : transaction?.currency;
    _currency = _initialCurrency;
    _initialAmountInCents = transaction == null
        ? 0
        : parseAmountInCents(hasOriginal ? originalAmount : transaction.amount);
    if (hasOriginal) {
      _rateController.text = transaction?.exchangeRate ?? '';
      if (_rateController.text.isEmpty) Future.microtask(_loadRate);
    }
    _initialDate = transaction == null
        ? _today
        : DateUtils.dateOnly(transaction.transactionDate);
    _date = _initialDate;

    if (transaction == null) return;

    // Editing starts from what is already there, so the page reads as the
    // record itself rather than a blank form.
    _titleController.text = transaction.title;
    _amountController.text = formatAmount(_initialAmountInCents);
    _notesController.text = transaction.notes ?? '';
    _type = transaction.type;
    _categoryId = transaction.category?.id;
    _showNotes = _notesController.text.trim().isNotEmpty;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _rateController.dispose();
    _notesFieldFocusNode.dispose();
    super.dispose();
  }

  /// Amount is typed right to left, so the field only ever holds whole cents.
  int get _amountInCents {
    final digits = _amountController.text.replaceAll(RegExp(r'\D'), '');
    return digits.isEmpty ? 0 : int.parse(digits);
  }

  /// Whether there is anything worth warning about before closing.
  bool get _hasUnsavedChanges {
    final transaction = widget.transaction;

    if (transaction == null) {
      return _amountInCents > 0 ||
          _titleController.text.trim().isNotEmpty ||
          _notesController.text.trim().isNotEmpty ||
          _categoryId != null ||
          _tagIds.isNotEmpty ||
          _date != _today ||
          _type != TransactionType.expense ||
          _isForeign;
    }

    return _amountInCents != _initialAmountInCents ||
        _currency != _initialCurrency ||
        _rateController.text != (transaction.exchangeRate ?? '') ||
        _titleController.text.trim() != transaction.title ||
        _notesController.text.trim() != (transaction.notes ?? '').trim() ||
        _categoryId != transaction.category?.id ||
        !setEquals(_tagIds, _initialTagIds) ||
        _date != _initialDate ||
        _type != transaction.type;
  }

  /// Loads the categories, most used first, so the chips in front of
  /// "Browse all" are the ones the user actually reaches for.
  Future<void> _loadCategories() async {
    var categories = <CategoryResponse>[];
    try {
      final categoryList = await ref
          .read(categoryServiceProvider)
          .getCategories(perPage: 100, sort: CategorySort.mostUsed);
      categories = categoryList.data;
    } on ProblemDetails catch (e) {
      log('Error occured: $e');
    }

    if (!mounted) return;

    setState(() {
      _categories = categories;
      _isLoadingCategories = false;
    });
  }

  /// The chips the form
  List<CategoryResponse> get _chipCategories {
    if (_categories.length <= _topCategoryCount) return _categories;

    final visible = _categories.take(_topCategoryCount).toList();
    final selectedIndex = _categories.indexWhere(
      (category) => category.id == _categoryId,
    );
    if (selectedIndex >= _topCategoryCount) {
      visible
        ..removeLast()
        ..add(_categories[selectedIndex]);
    }

    return visible;
  }

  /// Open the category picker sheet.
  Future<void> _browseCategories() async {
    var didManage = false;

    final picked = await showCategoryPickerSheet(
      context: context,
      categories: _categories,
      selectedId: _categoryId,
      onCategoriesManaged: () => didManage = true,
    );

    if (!mounted) return;

    if (didManage) {
      // reload again because categories may have been modified in the
      // category management page
      await _loadCategories();

      if (!mounted) return;
    }

    setState(() {
      if (picked != null) {
        // A category created inside the picker is not in the list we loaded.
        if (!_categories.any((category) => category.id == picked.id)) {
          _categories = [..._categories, picked];
        }
        _categoryId = picked.id;
        return;
      }

      // Whatever was selected may have just been hidden or deleted.
      if (didManage &&
          !_categories.any((category) => category.id == _categoryId)) {
        _categoryId = null;
      }
    });
  }

  /// Keeps the current list when loading fails.
  Future<void> _loadTags() async {
    var tags = _tags;
    try {
      tags = await ref.read(tagServiceProvider).getAllTags();
    } catch (e) {
      log('Error occured: $e');
    }

    if (!mounted) return;

    setState(() {
      _tags = tags;
      _isLoadingTags = false;
    });
  }

  /// Selected tags first, then the most used ones up to [_topTagCount].
  List<TagResponse> get _chipTags {
    final selected = _tags.where((tag) => _tagIds.contains(tag.id)).toList();
    final unselected = _tags.where((tag) => !_tagIds.contains(tag.id)).toList()
      ..sort((a, b) => b.transactionsCount.compareTo(a.transactionsCount));
    final remaining = _topTagCount - selected.length;

    if (remaining <= 0) return selected;

    return [...selected, ...unselected.take(remaining)];
  }

  Future<void> _browseTags() async {
    var didManage = false;

    final picked = await showTagPickerSheet(
      context: context,
      tags: _tags,
      selectedIds: _tagIds,
      onTagsManaged: () => didManage = true,
    );

    if (!mounted) return;

    if (didManage) {
      await _loadTags();

      if (!mounted) return;
    }

    setState(() {
      final knownIds = _tags.map((tag) => tag.id).toSet();

      if (picked != null) {
        // Tags created inside the picker are not in the list we loaded.
        _tags = [
          ..._tags,
          ...picked.where((tag) => !knownIds.contains(tag.id)),
        ];
        _tagIds = picked.map((tag) => tag.id).toSet();
        return;
      }

      // Selected tags may have just been deleted on the manage page.
      if (didManage) _tagIds.retainAll(knownIds);
    });
  }

  void _toggleTag(int id, bool selected) {
    setState(() {
      if (selected) {
        _tagIds.add(id);
        return;
      }

      _tagIds.remove(id);
    });
  }

  Future<void> _pickDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: _today,
    );
    if (selectedDate != null) _setDate(DateUtils.dateOnly(selectedDate));
  }

  void _setDate(DateTime date) {
    setState(() => _date = date);
    _loadRate();
  }

  Future<void> _pickCurrency() async {
    final picked = await showCurrencyPickerSheet(
      context: context,
      selected: _selectedCurrency,
      baseCurrency: ref.read(baseCurrencyProvider),
    );
    if (!mounted || picked == null || picked == _selectedCurrency) return;

    setState(() {
      _currency = picked;
      _rateController.clear();
      _rateDate = null;
      _rateError = null;
    });
    _loadRate();
  }

  /// Fetches the conversion rate on the selected date.
  Future<void> _loadRate() async {
    final base = ref.read(baseCurrencyProvider);
    final currency = _currency;
    if (!_isForeign || base == null || currency == null) return;

    final request = ++_rateRequest;
    setState(() {
      _isLoadingRate = true;
      _rateError = null;
    });

    try {
      final rate = await ref
          .read(rateServiceProvider)
          .getRate(currency, base, date: _date);
      if (!mounted || request != _rateRequest) return;

      setState(() {
        _rateController.text = '${rate.rate}';
        _rateDate = rate.date;
        _isLoadingRate = false;
      });
    } catch (e) {
      log('Error occured: $e');
      if (!mounted || request != _rateRequest) return;

      setState(() {
        _isLoadingRate = false;
        _rateError = 'Could not fetch the exchange rate. Enter it manually.';
        _showRate = true;
      });
    }
  }

  /// Closing is the cancel action now, so anything typed gets a confirmation.
  Future<void> _confirmClose() async {
    if (_isSaving) return;

    if (!_hasUnsavedChanges) {
      Navigator.pop(context);
      return;
    }

    final discarded = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: _isEditing ? 'Discard changes?' : 'Discard transaction?',
        message: 'What you entered will not be saved.',
        confirmLabel: 'Discard',
        action: () async {},
      ),
    );

    if (!mounted || discarded != true) return;

    Navigator.pop(context);
  }

  /// Creates or updates, depending on how the page was opened.
  Future<void> _submit(AddTransactionRequest request) async {
    final service = ref.read(transactionServiceProvider);
    final transaction = widget.transaction;

    if (transaction == null) {
      await service.createTransaction(request);
      return;
    }

    // Sending the create payload keeps the field names in one place, and it
    // clears whatever the user emptied out.
    await service.updateTransaction(transaction.id, request.toJson());
  }

  Future<void> _save() async {
    final isForeign = _isForeign;
    final convertedCents = _convertedCents;
    if (isForeign && convertedCents == null) {
      setState(() => _showRate = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isLoadingRate
                ? 'Still fetching the exchange rate.'
                : 'Enter the exchange rate.',
          ),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final notes = _notesController.text.trim();

    try {
      await _submit(
        AddTransactionRequest(
          title: _titleController.text.trim(),
          amount: (isForeign ? convertedCents! : _amountInCents) / 100,
          originalCurrency: isForeign ? _currency : null,
          originalAmount: isForeign ? _amountInCents / 100 : null,
          exchangeRate: isForeign ? _rate : null,
          type: _type,
          categoryId: _categoryId,
          tagIds: _tagIds.toList(),
          notes: notes.isEmpty ? null : notes,
          transactionDate: _date,
        ),
      );
    } on ProblemDetails catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.detail)));
      return;
    }

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = false);

    widget.onSaved();
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Transaction updated.' : 'Transaction added.',
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    if (_isLoadingCategories) {
      return Text(
        'Loading categories...',
        style: TextStyle(color: Theme.of(context).colorScheme.outline),
      );
    }

    return Wrap(
      spacing: 8,
      children: [
        for (final category in _chipCategories)
          ChoiceChip(
            label: Text(category.name),
            visualDensity: .comfortable, // slighly smaller than default
            selected: _categoryId == category.id,
            onSelected: _isSaving
                ? null
                : (selected) => setState(
                    () => _categoryId = selected ? category.id : null,
                  ),
          ),
        // The browse all chip.
        ActionChip(
          avatar: const Icon(Icons.search),
          visualDensity: .comfortable,
          label: Text(
            _categories.isEmpty
                ? 'Add category'
                : 'Browse all ${_categories.length}',
          ),
          onPressed: _isSaving ? null : _browseCategories,
        ),
      ],
    );
  }

  Widget _buildTagChips() {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isLoadingTags) {
      return Text(
        'Loading tags...',
        style: TextStyle(color: colorScheme.outline),
      );
    }

    return Wrap(
      spacing: 8,
      children: [
        for (final tag in _chipTags)
          FilterChip(
            avatar: CircleAvatar(
              radius: 6,
              backgroundColor:
                  parseTagColor(tag.color) ?? colorScheme.outlineVariant,
            ),
            label: Text(tag.name),
            visualDensity: .comfortable,
            selected: _tagIds.contains(tag.id),
            showCheckmark: false,
            onSelected: _isSaving
                ? null
                : (selected) => _toggleTag(tag.id, selected),
          ),
        ActionChip(
          avatar: const Icon(Icons.search),
          visualDensity: .comfortable,
          label: Text(_tags.isEmpty ? 'Add tag' : 'Browse all ${_tags.length}'),
          onPressed: _isSaving ? null : _browseTags,
        ),
      ],
    );
  }

  Widget _buildDateChips() {
    final yesterday = _today.subtract(const Duration(days: 1));
    final isToday = _date == _today;
    final isYesterday = _date == yesterday;
    final isPickedDate = !isToday && !isYesterday;

    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Today'),
          visualDensity: .comfortable,
          selected: isToday,
          onSelected: _isSaving ? null : (_) => _setDate(_today),
        ),
        ChoiceChip(
          label: const Text('Yesterday'),
          visualDensity: .comfortable,
          selected: isYesterday,
          onSelected: _isSaving ? null : (_) => _setDate(yesterday),
        ),
        ChoiceChip(
          // Icon only until a date is picked, then it doubles as the readout.
          label: isPickedDate
              ? Text(formatDate(_date))
              : const Icon(Icons.calendar_today_outlined, size: 18),
          visualDensity: .comfortable,
          selected: isPickedDate,
          showCheckmark: false,
          tooltip: 'Pick another date',
          onSelected: _isSaving ? null : (_) => _pickDate(),
        ),
      ],
    );
  }

  /// The converted amount and the exchange rate field.
  Widget _buildConversion(
    ColorScheme colorScheme,
    InputDecoration inputDecoration,
  ) {
    final base = ref.watch(baseCurrencyProvider);
    final rateDate = _rateDate;

    return ListenableBuilder(
      listenable: Listenable.merge([_amountController, _rateController]),
      builder: (context, _) {
        final converted = _convertedCents;
        final summary = _isLoadingRate
            ? 'Fetching exchange rate...'
            : converted == null
            ? (_rateError ?? 'Enter the exchange rate.')
            : '≈ ${currencyPrefix(base, ref.watch(currencyDisplayProvider).value ?? .symbol)}${formatAmount(converted)}';

        return Column(
          crossAxisAlignment: .stretch,
          children: [
            Row(
              mainAxisAlignment: .center,
              children: [
                Flexible(
                  child: Text(
                    summary,
                    textAlign: .center,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ),
                IconButton(
                  visualDensity: .compact,
                  onPressed: () => setState(() => _showRate = !_showRate),
                  icon: const Icon(Icons.edit, size: 18),
                  color: colorScheme.primary,
                  tooltip: _showRate
                      ? 'Hide exchange rate'
                      : 'Show exchange rate',
                ),
              ],
            ),
            if (_showRate)
              TextFormField(
                controller: _rateController,
                enabled: !_isSaving && !_isLoadingRate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: inputDecoration.copyWith(
                  labelText: '$base per 1 $_currency',
                  helperText: rateDate == null
                      ? null
                      : 'Rate on ${formatDate(rateDate)} from Frankfurter',
                ),
                validator: (value) {
                  final rate = double.tryParse(value?.trim() ?? '');
                  return rate == null || rate <= 0
                      ? 'Enter a rate greater than zero.'
                      : null;
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildNotesField(InputDecoration inputDecoration) {
    if (!_showNotes) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: _isSaving
              ? null
              : () {
                  setState(() => _showNotes = true);
                  _notesFieldFocusNode.requestFocus();
                },
          icon: const Icon(Icons.notes_outlined),
          label: const Text('Add notes'),
        ),
      );
    }

    return TextFormField(
      controller: _notesController,
      focusNode: _notesFieldFocusNode,
      enabled: !_isSaving,
      autofocus: !_isEditing,
      textCapitalization: TextCapitalization.sentences,
      maxLines: 2,
      decoration: inputDecoration.copyWith(
        labelText: 'Notes (optional)',
        suffixIcon: IconButton(
          onPressed: _isSaving
              ? null
              : () => setState(() {
                  _notesController.clear();
                  _showNotes = false;
                }),
          icon: const Icon(Icons.close),
          tooltip: 'Remove notes',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isIncome = _type == TransactionType.income;
    final inputDecoration = InputDecoration(
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey, width: 0),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
      fillColor: colorScheme.secondaryContainer,
      filled: true,
    );

    return PopScope(
      // The close button and the back gesture both route through the
      // confirmation instead of dropping what was typed.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;

        _confirmClose();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              // Pinned above the scrolling form so Save is always in reach.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.maybePop(context),
                      icon: const Icon(Icons.close),
                      tooltip: 'Close',
                    ),
                    const Gap(4),
                    Expanded(
                      child: AppBarText(
                        _isEditing ? 'Edit transaction' : 'Add transaction',
                      ),
                    ),
                    FilledButton(
                      onPressed: _isSaving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: isIncome
                            ? colorScheme.primary
                            : colorScheme.secondary,
                      ),
                      child: _isSaving
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : const Text('Save'),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildForm(colorScheme, inputDecoration)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(ColorScheme colorScheme, InputDecoration inputDecoration) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        keyboardDismissBehavior: .onDrag,
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Expense'),
                  icon: Icon(Icons.arrow_upward),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Income'),
                  icon: Icon(Icons.arrow_downward),
                ),
              ],
              selected: {_type},
              onSelectionChanged: _isSaving
                  ? null
                  : (value) => setState(() => _type = value.first),
            ),
            const Gap(16),
            Text(
              'Amount',
              textAlign: TextAlign.center,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: _isSaving ? null : _pickCurrency,
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      Text(
                        _currency ?? ref.watch(baseCurrencyProvider) ?? '',
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: TextFormField(
                    controller: _amountController,
                    enabled: !_isSaving,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                    ),
                    keyboardType: TextInputType.number,
                    // Digits land in the cents column first, so "300"
                    // reads as 3.00.
                    inputFormatters: const [_AmountInputFormatter()],
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: '0.00',
                      hintStyle: TextStyle(
                        color: colorScheme.outlineVariant,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                      errorStyle: const TextStyle(height: 1.2),
                    ),
                    validator: (_) => _amountInCents <= 0
                        ? 'Enter an amount greater than zero.'
                        : null,
                  ),
                ),
              ],
            ),
            if (_isForeign) _buildConversion(colorScheme, inputDecoration),
            const Gap(12),
            TextFormField(
              controller: _titleController,
              enabled: !_isSaving,
              textCapitalization: TextCapitalization.sentences,
              decoration: inputDecoration.copyWith(
                labelText: 'Title',
                hintText: 'e.g. Lunch, Coffee, etc',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a title.'
                  : null,
            ),
            const Gap(16),
            SectionLabel(label: 'Category (optional)'),
            _buildCategoryChips(),
            const Gap(16),
            SectionLabel(label: 'Tags (optional)'),
            _buildTagChips(),
            const Gap(16),
            SectionLabel(label: 'Date'),
            _buildDateChips(),
            const Gap(8),
            _buildNotesField(inputDecoration),
          ],
        ),
      ),
    );
  }
}

/// Fills the amount from the right, so every keystroke pushes the digits up a
/// column: `3` is 0.03, `30` is 0.30, `300` is 3.00.
class _AmountInputFormatter extends TextInputFormatter {
  const _AmountInputFormatter();

  static const _maxDigits = 9;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp('^0+'), '');

    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > _maxDigits) return oldValue;

    final text = formatAmount(int.parse(digits));

    // The caret belongs at the end, since typing only ever appends.
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
