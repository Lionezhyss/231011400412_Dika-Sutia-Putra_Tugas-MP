class Expense {
  final int? id;
  final String date;
  final String category;
  final double amount;
  final String description;

  Expense({
    this.id,
    required this.date,
    required this.category,
    required this.amount,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'category': category,
      'amount': amount,
      'description': description,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      date: map['date'],
      category: map['category'],
      amount: map['amount'],
      description: map['description'],
    );
  }
}
