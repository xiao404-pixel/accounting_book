import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/transaction_record.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({required this.transactions, super.key});

  final List<TransactionRecord> transactions;

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final records = widget.transactions.where((record) {
      return record.date.year == _selectedMonth.year &&
          record.date.month == _selectedMonth.month;
    }).toList();
    final income = records
        .where((record) => record.isIncome)
        .fold<int>(0, (sum, record) => sum + record.amount);
    final expense = records
        .where((record) => !record.isIncome)
        .fold<int>(0, (sum, record) => sum + record.amount);
    final expensesByCategory = _expensesByCategory(records);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text('統計分析')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
          children: [
            _MonthPicker(
              selectedMonth: _selectedMonth,
              onPrevious: () => _changeMonth(-1),
              onNext: () => _changeMonth(1),
            ),
            const SizedBox(height: 16),
            _MonthlySummary(income: income, expense: expense),
            const SizedBox(height: 24),
            Text('收入與支出', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            _IncomeExpenseBarChart(income: income, expense: expense),
            const SizedBox(height: 24),
            Text('支出分類', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            _ExpensePieChart(
              categoryAmounts: expensesByCategory,
              totalExpense: expense,
            ),
          ],
        ),
      ),
    );
  }

  List<MapEntry<String, int>> _expensesByCategory(
    List<TransactionRecord> records,
  ) {
    final totals = <String, int>{};
    for (final record in records.where((record) => !record.isIncome)) {
      totals.update(
        record.category,
        (amount) => amount + record.amount,
        ifAbsent: () => record.amount,
      );
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }
}

class _MonthPicker extends StatelessWidget {
  const _MonthPicker({
    required this.selectedMonth,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime selectedMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
            tooltip: '上個月',
          ),
          Text(
            '${selectedMonth.year} 年 ${selectedMonth.month} 月',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
            tooltip: '下個月',
          ),
        ],
      ),
    );
  }
}

class _MonthlySummary extends StatelessWidget {
  const _MonthlySummary({required this.income, required this.expense});

  final int income;
  final int expense;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: '總收入',
                    amount: income,
                    color: AppColors.income,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Metric(
                    label: '總支出',
                    amount: expense,
                    color: AppColors.expense,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('本月結餘', style: Theme.of(context).textTheme.titleMedium),
                Text(
                  CurrencyFormatter.twd(income - expense),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            CurrencyFormatter.twd(amount),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _IncomeExpenseBarChart extends StatelessWidget {
  const _IncomeExpenseBarChart({required this.income, required this.expense});

  final int income;
  final int expense;

  @override
  Widget build(BuildContext context) {
    final largestAmount = income > expense ? income : expense;
    final maxY = largestAmount == 0 ? 100.0 : largestAmount * 1.25;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
        child: SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              barTouchData: BarTouchData(enabled: false),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: true, drawVerticalLine: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    getTitlesWidget: (value, meta) =>
                        Text(value.toInt().toString()),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final text = value.toInt() == 0 ? '收入' : '支出';
                      return SideTitleWidget(meta: meta, child: Text(text));
                    },
                  ),
                ),
              ),
              barGroups: [
                _barGroup(0, income.toDouble(), AppColors.income),
                _barGroup(1, expense.toDouble(), AppColors.expense),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BarChartGroupData _barGroup(int x, double amount, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: amount,
          color: color,
          width: 32,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }
}

class _ExpensePieChart extends StatelessWidget {
  const _ExpensePieChart({
    required this.categoryAmounts,
    required this.totalExpense,
  });

  final List<MapEntry<String, int>> categoryAmounts;
  final int totalExpense;

  static const _colors = [
    Color(0xFFE05D5D),
    Color(0xFFF29F58),
    Color(0xFF8A75D1),
    Color(0xFF4A90C2),
    Color(0xFF38A88A),
    Color(0xFF7B8794),
  ];

  @override
  Widget build(BuildContext context) {
    if (categoryAmounts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Icon(Icons.pie_chart_outline, size: 48),
              const SizedBox(height: 8),
              const Text('這個月尚無支出資料'),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 48,
                  sections: [
                    for (var index = 0; index < categoryAmounts.length; index++)
                      _section(categoryAmounts[index], index),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                for (var index = 0; index < categoryAmounts.length; index++)
                  _LegendItem(
                    entry: categoryAmounts[index],
                    color: _colors[index % _colors.length],
                    totalExpense: totalExpense,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  PieChartSectionData _section(MapEntry<String, int> entry, int index) {
    final percent = entry.value / totalExpense * 100;
    return PieChartSectionData(
      color: _colors[index % _colors.length],
      value: entry.value.toDouble(),
      title: '${percent.round()}%',
      radius: 58,
      titleStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.entry,
    required this.color,
    required this.totalExpense,
  });

  final MapEntry<String, int> entry;
  final Color color;
  final int totalExpense;

  @override
  Widget build(BuildContext context) {
    final percent = (entry.value / totalExpense * 100).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text('${entry.key} $percent%'),
      ],
    );
  }
}
