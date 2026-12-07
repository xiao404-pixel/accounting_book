import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_record.dart';
import '../widgets/recent_transaction_tile.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({
    required this.transactions,
    required this.onAddTransaction,
    required this.onEditTransaction,
    required this.onDeleteTransaction,
    super.key,
  });

  final List<TransactionRecord> transactions;
  final VoidCallback onAddTransaction;
  final ValueChanged<TransactionRecord> onEditTransaction;
  final Future<void> Function(TransactionRecord) onDeleteTransaction;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  TransactionType? _typeFilter;
  DateTime? _dateFilter;

  List<TransactionRecord> get _filteredTransactions {
    final records = widget.transactions.where((record) {
      final matchesType = _typeFilter == null || record.type == _typeFilter;
      final matchesDate =
          _dateFilter == null || DateUtils.isSameDay(record.date, _dateFilter);
      return matchesType && matchesDate;
    }).toList();
    records.sort((a, b) => b.date.compareTo(a.date));
    return records;
  }

  Future<void> _selectFilterDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _dateFilter ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selected != null) setState(() => _dateFilter = selected);
  }

  @override
  Widget build(BuildContext context) {
    final records = _filteredTransactions;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('記帳紀錄'),
          actions: [
            IconButton(
              onPressed: _selectFilterDate,
              tooltip: '依日期篩選',
              icon: Badge(
                isLabelVisible: _dateFilter != null,
                child: const Icon(Icons.calendar_month_outlined),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            _FilterBar(
              selectedType: _typeFilter,
              selectedDate: _dateFilter,
              onTypeChanged: (type) => setState(() => _typeFilter = type),
              onClearDate: () => setState(() => _dateFilter = null),
            ),
            Expanded(
              child: records.isEmpty
                  ? _EmptyTransactions(
                      showAddButton: widget.transactions.isEmpty,
                      onAddTransaction: widget.onAddTransaction,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final record = records[index];
                        return Dismissible(
                          key: ValueKey(record.id),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) async {
                            await widget.onDeleteTransaction(record);
                            return false;
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            decoration: BoxDecoration(
                              color: AppColors.expense,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                            ),
                          ),
                          child: Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => widget.onEditTransaction(record),
                              child: RecentTransactionTile(record: record),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selectedType,
    required this.selectedDate,
    required this.onTypeChanged,
    required this.onClearDate,
  });

  final TransactionType? selectedType;
  final DateTime? selectedDate;
  final ValueChanged<TransactionType?> onTypeChanged;
  final VoidCallback onClearDate;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('全部'),
            selected: selectedType == null,
            onSelected: (_) => onTypeChanged(null),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('收入'),
            selected: selectedType == TransactionType.income,
            onSelected: (_) => onTypeChanged(TransactionType.income),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('支出'),
            selected: selectedType == TransactionType.expense,
            onSelected: (_) => onTypeChanged(TransactionType.expense),
          ),
          if (selectedDate != null) ...[
            const SizedBox(width: 8),
            InputChip(
              label: Text(DateFormatter.short(selectedDate!)),
              onDeleted: onClearDate,
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions({
    required this.showAddButton,
    required this.onAddTransaction,
  });

  final bool showAddButton;
  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 64),
            const SizedBox(height: 16),
            Text('沒有符合的紀錄', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              showAddButton ? '點選下方按鈕，開始記錄第一筆收支。' : '請調整篩選條件後再試一次。',
              textAlign: TextAlign.center,
            ),
            if (showAddButton) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onAddTransaction,
                icon: const Icon(Icons.add),
                label: const Text('新增記帳'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
