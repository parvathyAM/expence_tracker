class Savings {
  final String id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime createdDate;
  final String category;

  Savings({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.createdDate,
    this.category = 'General',
  });

  double get progressPercentage =>
      (currentAmount / targetAmount * 100).clamp(0, 100);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'createdDate': createdDate.millisecondsSinceEpoch,
      'category': category,
    };
  }

  factory Savings.fromMap(Map<String, dynamic> map) {
    return Savings(
      id: map['id'] as String,
      title: map['title'] as String,
      targetAmount: map['targetAmount'] as double,
      currentAmount: map['currentAmount'] as double,
      createdDate: DateTime.fromMillisecondsSinceEpoch(
        map['createdDate'] as int,
      ),
      category: map['category'] as String? ?? 'General',
    );
  }
}
