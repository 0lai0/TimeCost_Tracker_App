class Expense {
  final String id;
  final String description;
  final double amount;
  final DateTime date;

  Expense({
    String? id,
    required this.description,
    required this.amount,
    required this.date,
  }) : id = id ?? DateTime.now().toIso8601String();
}
