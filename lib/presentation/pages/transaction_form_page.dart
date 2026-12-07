import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/transaction_categories.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_record.dart';

class TransactionFormPage extends StatefulWidget {
  const TransactionFormPage({this.initialRecord, super.key});

  final TransactionRecord? initialRecord;

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late DateTime _date;
  late String _category;

  bool get _isEditing => widget.initialRecord != null;

  @override
  void initState() {
    super.initState();
    final record = widget.initialRecord;
    _type = record?.type ?? TransactionType.expense;
    _date = record?.date ?? DateTime.now();
    _category = record?.category ?? TransactionCategories.expense.first;
    _amountController = TextEditingController(
      text: record?.amount.toString() ?? '',
    );
    _noteController = TextEditingController(text: record?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selected != null) setState(() => _date = selected);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final record = TransactionRecord(
      id:
          widget.initialRecord?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      type: _type,
      amount: int.parse(_amountController.text),
      date: _date,
      category: _category,
      note: _noteController.text.trim(),
    );
    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    final categories = TransactionCategories.forType(_type);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '編輯紀錄' : '新增記帳'),
        actions: [TextButton(onPressed: _save, child: const Text('儲存'))],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('支出'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('收入'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) {
                  final nextType = selection.first;
                  setState(() {
                    _type = nextType;
                    _category = TransactionCategories.forType(nextType).first;
                  });
                },
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: '金額',
                  prefixText: 'NT\$ ',
                  hintText: '例如：120',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final amount = int.tryParse(value ?? '');
                  return amount == null || amount <= 0 ? '請輸入大於 0 的金額' : null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                key: ValueKey(_type),
                initialValue: _category,
                decoration: const InputDecoration(labelText: '分類'),
                items: categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('日期：${DateFormatter.full(_date)}'),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: '備註（選填）',
                  hintText: '例如：和同學吃午餐',
                ),
                maxLength: 100,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(_isEditing ? '儲存修改' : '新增紀錄'),
                style: FilledButton.styleFrom(
                  backgroundColor: _type == TransactionType.income
                      ? AppColors.income
                      : AppColors.expense,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
