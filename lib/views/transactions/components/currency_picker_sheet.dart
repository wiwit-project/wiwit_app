import 'package:material_ui/material_ui.dart';

import '../../../shared/components/search_text_field.dart';
import '../../../shared/models/currency.dart';

/// Lets the user pick a currency.
Future<String?> showCurrencyPickerSheet({
  required BuildContext context,
  required String? selected,
  required String? baseCurrency,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.85,
    ),
    builder: (_) =>
        CurrencyPickerSheet(selected: selected, baseCurrency: baseCurrency),
  );
}

class CurrencyPickerSheet extends StatefulWidget {
  const CurrencyPickerSheet({
    super.key,
    required this.selected,
    required this.baseCurrency,
  });

  final String? selected;
  final String? baseCurrency;

  @override
  State<CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<CurrencyPickerSheet> {
  final _searchController = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// The base currency first, then the rest alphabetically.
  List<Currency> get _matches {
    final query = _query.trim().toLowerCase();
    final base = Currency.fromIsoCode(widget.baseCurrency ?? '');

    return [?base, ...Currency.values.where((c) => c != base)]
        .where(
          (c) =>
              query.isEmpty ||
              c.isoCode.toLowerCase().contains(query) ||
              c.currencyName.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final matches = _matches;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SearchTextField(
            controller: _searchController,
            hintText: 'Search currencies',
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Flexible(
          child: ListView.builder(
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final currency = matches[index];
              final isBase = currency.isoCode == widget.baseCurrency;

              return ListTile(
                leading: SizedBox(
                  width: 48,
                  child: Text(
                    currency.isoCode,
                    style: const TextStyle(fontWeight: .w700),
                  ),
                ),
                title: Text(currency.currencyName),
                subtitle: isBase ? const Text('Base currency') : null,
                trailing: currency.isoCode == widget.selected
                    ? Icon(Icons.check, color: colorScheme.primary)
                    : null,
                onTap: () => Navigator.pop(context, currency.isoCode),
              );
            },
          ),
        ),
      ],
    );
  }
}
