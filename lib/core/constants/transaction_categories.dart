import '../../models/transaction_record.dart';

abstract final class TransactionCategories {
  static const expense = ['飲食', '交通', '娛樂', '生活用品', '學習', '其他'];
  static const income = ['零用錢', '打工薪資', '獎學金', '其他收入'];

  static List<String> forType(TransactionType type) {
    return type == TransactionType.income ? income : expense;
  }
}
