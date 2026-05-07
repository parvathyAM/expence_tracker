import 'transaction_type.dart';

class Expense {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final bool isIncome;
  final TransactionType type;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    this.isIncome = false,
    TransactionType? type,
  }) : type = type ?? _inferType(isIncome);

  static TransactionType _inferType(bool isIncome) {
    return isIncome ? TransactionType.income : TransactionType.expense;
  }

  // Convert Expense to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
      'category': category,
      'isIncome': isIncome ? 1 : 0,
      'type': type.value,
    };
  }

  // Create Expense from Map (database row)
  factory Expense.fromMap(Map<String, dynamic> map) {
    final type = TransactionType.fromString(
      map['type'] as String? ?? 'expense',
    );
    return Expense(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: map['amount'] as double,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      category: map['category'] as String,
      isIncome: (map['isIncome'] as int) == 1,
      type: type,
    );
  }
}
