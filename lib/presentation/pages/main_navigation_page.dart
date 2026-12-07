import 'package:flutter/material.dart';

import '../../models/transaction_record.dart';
import '../../services/database_service.dart';
import 'dashboard_page.dart';
import 'statistics_page.dart';
import 'transaction_form_page.dart';
import 'transactions_page.dart';

/// Loads database records and provides CRUD callbacks to the presentation pages.
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  var _selectedIndex = 0;
  final List<TransactionRecord> _transactions = [];
  var _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final records = await DatabaseService.instance.getTransactions();
      if (!mounted) return;
      setState(() {
        _transactions
          ..clear()
          ..addAll(records);
        _loadError = null;
      });
    } catch (error) {
      debugPrint('Unable to load transactions: $error');
      if (!mounted) return;
      setState(() => _loadError = '無法讀取本機資料，請重新啟動 App 後再試一次。');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openTransactionForm([TransactionRecord? record]) async {
    final result = await Navigator.of(context).push<TransactionRecord>(
      MaterialPageRoute(
        builder: (context) => TransactionFormPage(initialRecord: record),
      ),
    );
    if (result == null || !mounted) return;

    try {
      if (record == null) {
        await DatabaseService.instance.insertTransaction(result);
      } else {
        await DatabaseService.instance.updateTransaction(result);
      }
      await _loadTransactions();
    } catch (error) {
      debugPrint('Unable to save transaction: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('儲存失敗，請再試一次。')));
    }
  }

  Future<void> _deleteTransaction(TransactionRecord record) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('刪除這筆紀錄？'),
        content: Text('「${record.category} ${record.amount} 元」將無法復原。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('刪除'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    try {
      await DatabaseService.instance.deleteTransaction(record.id);
      await _loadTransactions();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已刪除紀錄。')));
    } catch (error) {
      debugPrint('Unable to delete transaction: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('刪除失敗，請再試一次。')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 56),
                const SizedBox(height: 16),
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    setState(() => _isLoading = true);
                    _loadTransactions();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('重新嘗試'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final pages = [
      DashboardPage(
        transactions: _transactions,
        onAddTransaction: () => _openTransactionForm(),
        onViewTransactions: () => setState(() => _selectedIndex = 1),
      ),
      TransactionsPage(
        transactions: _transactions,
        onAddTransaction: () => _openTransactionForm(),
        onEditTransaction: _openTransactionForm,
        onDeleteTransaction: _deleteTransaction,
      ),
      StatisticsPage(transactions: _transactions),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTransactionForm(),
        icon: const Icon(Icons.add),
        label: const Text('新增記帳'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首頁',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: '記帳紀錄',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: '統計分析',
          ),
        ],
      ),
    );
  }
}
