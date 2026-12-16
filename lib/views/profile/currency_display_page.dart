import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/components/header_text.dart';
import '../../shared/models/wiwit_api/enums.dart';
import '../../shared/models/wiwit_api/transactions/transaction_response.dart';
import '../../shared/providers/currency_display_provider.dart';
import '../../shared/utils/format_utils.dart';
import '../home/components/transaction_tile.dart';
import 'components/settings_section_card.dart';
import 'components/settings_section_label.dart';

/// Settings page to choose how currency amounts are presented.
class CurrencyDisplayPage extends ConsumerWidget {
  const CurrencyDisplayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(currencyDisplayProvider).value ?? .symbol;
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back',
                  ),
                  const Gap(4),
                  const AppBarText('Currency'),
                ],
              ),
              const Gap(16),
              SettingsSectionCard(
                child: RadioGroup<CurrencyDisplay>(
                  groupValue: selected,
                  onChanged: (picked) {
                    if (picked == null) return;
                    ref
                        .read(currencyDisplayProvider.notifier)
                        .setDisplay(picked);
                  },
                  child: Column(
                    children: [
                      const _DisplayOption(
                        value: .symbol,
                        title: 'Symbol',
                        description: r'Short and familiar, like RM, $ or €',
                      ),
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.2),
                      ),
                      const _DisplayOption(
                        value: .code,
                        title: 'Code',
                        description:
                            'Three-letter ISO code, like MYR, USD or EUR.',
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(24),
              const SettingsSectionLabel('Preview'),
              const Gap(8),
              // fade out list
              ShaderMask(
                blendMode: .dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: .topCenter,
                  end: .bottomCenter,
                  colors: [Colors.black, Colors.transparent],
                  stops: [0.5, 1],
                ).createShader(bounds),
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    for (final transaction in currencyPreviewTransactions(now))
                      TransactionTile(transaction: transaction),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DisplayOption extends StatelessWidget {
  const _DisplayOption({
    required this.value,
    required this.title,
    required this.description,
  });

  final CurrencyDisplay value;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<CurrencyDisplay>(
      value: value,
      controlAffinity: .trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(fontWeight: .w600),
      ),
      subtitle: Text(description),
    );
  }
}

/// Currency setting preview.
List<TransactionResponse> currencyPreviewTransactions(DateTime now) {
  final yesterday = now.subtract(const Duration(days: 1));

  TransactionResponse sample({
    required int id,
    required String title,
    required TransactionType type,
    required String amount,
    required String category,
    required DateTime date,
    String? originalCurrency,
    String? originalAmount,
  }) => TransactionResponse(
    id: id,
    title: title,
    type: type,
    amount: amount,
    currency: 'MYR',
    originalCurrency: originalCurrency,
    originalAmount: originalAmount,
    category: TransactionCategoryResponse(
      id: id,
      name: category,
      isActive: true,
    ),
    notes: null,
    transactionDate: date,
    createdAt: date,
    updatedAt: date,
  );

  return [
    sample(
      id: 1,
      title: 'Salary',
      type: .income,
      amount: '3200.00',
      category: 'Income',
      date: now,
    ),
    sample(
      id: 2,
      title: 'App subscription',
      type: .expense,
      amount: '44.20',
      category: 'Subscriptions',
      date: now,
      originalCurrency: 'USD',
      originalAmount: '9.99',
    ),
    sample(
      id: 3,
      title: 'Grab Food',
      type: .expense,
      amount: '20.40',
      category: 'Food',
      date: yesterday,
      originalCurrency: 'JPY',
      originalAmount: '680',
    ),
    sample(
      id: 4,
      title: 'Perfume',
      type: .expense,
      amount: '86.40',
      category: 'Shopping',
      date: yesterday,
      originalCurrency: 'SAR',
      originalAmount: '70',
    ),
  ];
}
