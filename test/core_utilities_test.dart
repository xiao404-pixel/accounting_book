import 'package:accounting_book/core/constants/transaction_categories.dart';
import 'package:accounting_book/core/utils/currency_formatter.dart';
import 'package:accounting_book/core/utils/date_formatter.dart';
import 'package:accounting_book/models/transaction_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TransactionRecord', () {
    test('converts to and from a SQLite-compatible map', () {
      final record = TransactionRecord(
        id: 'test-id',
        type: TransactionType.expense,
        amount: 1350,
        date: DateTime(2026, 11, 23),
        category: '飲食',
        note: '期末聚餐',
      );

      final restored = TransactionRecord.fromMap(record.toMap());

      expect(restored.id, record.id);
      expect(restored.type, TransactionType.expense);
      expect(restored.amount, 1350);
      expect(restored.date, DateTime(2026, 11, 23));
      expect(restored.category, '飲食');
      expect(restored.note, '期末聚餐');
    });

    test('copyWith keeps fields that are not replaced', () {
      final record = TransactionRecord(
        id: '1',
        type: TransactionType.income,
        amount: 500,
        date: DateTime(2026, 11, 1),
        category: '零用錢',
      );

      final changed = record.copyWith(amount: 800, note: '本週零用錢');

      expect(changed.type, TransactionType.income);
      expect(changed.amount, 800);
      expect(changed.category, '零用錢');
      expect(changed.note, '本週零用錢');
    });
  });

  group('Formatting and categories', () {
    test('formats Taiwanese dollars and dates consistently', () {
      expect(CurrencyFormatter.twd(1234567), 'NT\$1,234,567');
      expect(DateFormatter.short(DateTime(2026, 2, 3)), '2026/02/03');
      expect(DateFormatter.full(DateTime(2026, 2, 3)), '2026 年 2 月 3 日');
    });

    test('returns the required category list for each transaction type', () {
      expect(
        TransactionCategories.forType(TransactionType.expense),
        containsAll(['飲食', '交通', '娛樂']),
      );
      expect(
        TransactionCategories.forType(TransactionType.income),
        containsAll(['零用錢', '打工薪資', '獎學金']),
      );
    });
  });
}
