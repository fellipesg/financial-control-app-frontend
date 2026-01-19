class Card {
  final int id;
  final int userId;
  final String name;
  final String brand;
  final String bank;
  final DateTime dueDate;
  final DateTime bestPurchaseDate;
  final List<String> loyaltyPrograms;

  Card({
    required this.id,
    required this.userId,
    required this.name,
    required this.brand,
    required this.bank,
    required this.dueDate,
    required this.bestPurchaseDate,
    required this.loyaltyPrograms,
  });

  factory Card.fromJson(Map<String, dynamic> json) {
    return Card(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      brand: json['brand'],
      bank: json['bank'],
      dueDate: DateTime.parse(json['due_date']),
      bestPurchaseDate: DateTime.parse(json['best_purchase_date']),
      loyaltyPrograms: List<String>.from(json['loyalty_programs'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'brand': brand,
      'bank': bank,
      'due_date': dueDate.toIso8601String().split('T')[0],
      'best_purchase_date': bestPurchaseDate.toIso8601String().split('T')[0],
      'loyalty_programs': loyaltyPrograms,
    };
  }
}
