class ExpenseCategory {
  final String name;
  final int amount;

  ExpenseCategory({
    required this.name,
    required this.amount,
  });

  // Updated fromMap factory
  factory ExpenseCategory.fromMap(Map<String, dynamic> map) {
    return ExpenseCategory(
      name: map['name'] as String, // Explicit type casting
      amount: map['amount'] as int, // Explicit type casting
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
    };
  }
}

class ExpenseItem {
  final String location;
  final int amount;
  final DateTime date;
  final String? description;
  final List<ExpenseCategory> categories;
  final String? id;

  ExpenseItem({
    required this.location,
    required this.amount,
    required this.date,
    this.description,
    required this.categories,
    this.id,
  });

  // Updated fromMap factory
  factory ExpenseItem.fromMap(Map<String, dynamic> map) {
    return ExpenseItem(
      id: map['id'] as String?,
      location: map['location'] as String,
      amount: map['amount'] as int,
      date: DateTime.parse(map['date'] as String),
      description: map['description'] as String?,
      categories: (map['categories'] as List<dynamic>)
          .map((e) => ExpenseCategory.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'location': location,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
      'categories': categories.map((e) => e.toMap()).toList(),
      if (id != null) 'id': id,
    };
  }
}