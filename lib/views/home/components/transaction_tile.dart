import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/models/wiwit_api/enums.dart';
import '../../../shared/models/wiwit_api/transactions/transaction_response.dart';
import '../../../shared/providers/currency_display_provider.dart';
import '../../../shared/utils/format_utils.dart';
import 'transaction_tag_line.dart';

/// A single transaction row in the recent transactions list.
class TransactionTile extends ConsumerWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final TransactionResponse transaction;

  /// Opens the detail sheet for this row.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = transaction.type == TransactionType.income;
    final originalAmount = transaction.originalAmount;
    final hasOriginal =
        transaction.originalCurrency != null && originalAmount != null;
    final currency = hasOriginal
        ? transaction.originalCurrency
        : transaction.currency;
    final amount = hasOriginal ? originalAmount : transaction.amount;
    final display = ref.watch(currencyDisplayProvider).value ?? .symbol;

    return Card(
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ListTile(
        title: Text(
          transaction.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: TransactionTagLine(
          category: transaction.category?.name ?? 'Uncategorized',
          tags: transaction.tags,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isIncome ? '+' : '-'}${currencyPrefix(currency, display)}${formatAmount(parseAmountInCents(amount))}',
              style: TextStyle(
                color: isIncome ? Colors.green : Colors.red,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              formatRelativeDate(transaction.transactionDate),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
