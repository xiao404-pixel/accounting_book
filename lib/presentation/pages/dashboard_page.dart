import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/transaction_record.dart';
import '../widgets/recent_transaction_tile.dart';
import '../widgets/summary_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    required this.transactions,
    required this.onAddTransaction,
    required this.onViewTransactions,
    super.key,
  });

  final List<TransactionRecord> transactions;
  final VoidCallback onAddTransaction;
  final VoidCallback onViewTransactions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final thisMonth = transactions.where(
      (record) =>
          record.date.year == now.year && record.date.month == now.month,
    );
    final income = thisMonth
        .where((record) => record.isIncome)
        .fold<int>(0, (sum, record) => sum + record.amount);
    final expense = thisMonth
        .where((record) => !record.isIncome)
        .fold<int>(0, (sum, record) => sum + record.amount);
    final recent = [...transactions]..sort((a, b) => b.date.compareTo(a.date));

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            title: const Text(AppStrings.appNameZh),
            actions: [
              IconButton(
                onPressed: onAddTransaction,
                icon: const Icon(Icons.add_circle_outline),
                tooltip: '新增記帳',
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text('本月收支', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                _BalanceCard(balance: income - expense),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        label: '本月收入',
                        amount: income,
                        icon: Icons.south_west_rounded,
                        color: AppColors.income,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        label: '本月支出',
                        amount: expense,
                        icon: Icons.north_east_rounded,
                        color: AppColors.expense,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('最近紀錄', style: textTheme.titleLarge),
                    TextButton(
                      onPressed: onViewTransactions,
                      child: const Text('查看全部'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (recent.isEmpty)
                  _EmptyRecentTransactions(onAddTransaction: onAddTransaction)
                else
                  Card(
                    child: Column(
                      children: [
                        for (
                          var index = 0;
                          index < recent.take(3).length;
                          index++
                        ) ...[
                          RecentTransactionTile(record: recent[index]),
                          if (index < recent.take(3).length - 1)
                            const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('目前可用餘額', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.twd(balance),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text('截至今天', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _EmptyRecentTransactions extends StatelessWidget {
  const _EmptyRecentTransactions({required this.onAddTransaction});

  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.receipt_long_outlined, size: 40),
            const SizedBox(height: 8),
            const Text('還沒有收支紀錄'),
            TextButton(
              onPressed: onAddTransaction,
              child: const Text('新增第一筆記帳'),
            ),
          ],
        ),
      ),
    );
  }
}
