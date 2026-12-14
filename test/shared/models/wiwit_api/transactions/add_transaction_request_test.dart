import 'package:flutter_test/flutter_test.dart';
import 'package:wiwit_app/shared/models/wiwit_api/enums.dart';
import 'package:wiwit_app/shared/models/wiwit_api/transactions/add_transaction_request.dart';

void main() {
  final date = DateTime(2026, 12, 14);

  test('sends the foreign currency details', () {
    final json = AddTransactionRequest(
      title: 'Ramen',
      amount: 38.75,
      originalCurrency: 'JPY',
      originalAmount: 1500,
      exchangeRate: 0.025831,
      type: TransactionType.expense,
      transactionDate: date,
    ).toJson();

    expect(json['amount'], 38.75);
    expect(json['original_currency'], 'JPY');
    expect(json['original_amount'], 1500);
    expect(json['exchange_rate'], 0.025831);
    expect(json['transaction_date'], '2026-12-14');
  });

  test('clears the foreign currency for a base currency amount', () {
    final json = AddTransactionRequest(
      title: 'Lunch',
      amount: 12.3,
      type: TransactionType.expense,
      transactionDate: date,
    ).toJson();

    expect(json.containsKey('original_currency'), isTrue);
    expect(json['original_currency'], isNull);
    expect(json.containsKey('original_amount'), isFalse);
    expect(json.containsKey('exchange_rate'), isFalse);
  });
}
