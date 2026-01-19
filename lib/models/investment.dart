class Investment {
  final int id;
  final int userId;
  final String name;
  final String bank;
  final double returnPercentage;

  Investment({
    required this.id,
    required this.userId,
    required this.name,
    required this.bank,
    required this.returnPercentage,
  });

  factory Investment.fromJson(Map<String, dynamic> json) {
    return Investment(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      bank: json['bank'],
      returnPercentage: _toDouble(json['return_percentage']),
    );
  }
  
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'bank': bank,
      'return_percentage': returnPercentage,
    };
  }
}
