import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_record.dart';

class RecentTransactionTile extends StatelessWidget {
  const RecentTransactionTile({required this.record, super.key});

  final TransactionRecord record;

  @override
  Widget build(BuildContext context) {
    final color = record.isIncome ? AppColors.income : AppColors.expense;
    final sign = record.isIncome ? '+' : '-';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color,
        child: Icon(_categoryIcon(record.category)),
      ),
      title: Text(record.note.isEmpty ? record.category : record.note),
      subtitle: Text('${record.category}・${DateFormatter.short(record.date)}'),
      trailing: Text(
        '$sign${CurrencyFormatter.twd(record.amount)}',
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case '飲食':
        return Icons.restaurant_outlined;
      case '交通':
        return Icons.directions_subway_outlined;
      case '娛樂':
        return Icons.movie_outlined;
      case '學習':
        return Icons.menu_book_outlined;
      case '打工薪資':
        return Icons.work_outline;
      case '獎學金':
        return Icons.school_outlined;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }
}
