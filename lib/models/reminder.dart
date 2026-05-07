class Reminder {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  bool isCompleted;

  Reminder({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: map['amount'] as double,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      isCompleted: (map['isCompleted'] as int) == 1,
    );
  }
}
