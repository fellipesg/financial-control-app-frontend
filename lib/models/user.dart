class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? postalCode;
  final String? street;
  final String? number;
  final String? complement;
  final String? neighborhood;
  final String? city;
  final String? state;
  final String? country;
  final String? profession;
  final String? avatar;
  final double? income;
  final String? provider;
  final String? providerId;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.postalCode,
    this.street,
    this.number,
    this.complement,
    this.neighborhood,
    this.city,
    this.state,
    this.country,
    this.profession,
    this.avatar,
    this.income,
    this.provider,
    this.providerId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      postalCode: json['postal_code'],
      street: json['street'],
      number: json['number'],
      complement: json['complement'],
      neighborhood: json['neighborhood'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      profession: json['profession'],
      avatar: json['avatar'],
      income: json['income'] != null ? _toDouble(json['income']) : null,
      provider: json['provider'],
      providerId: json['provider_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'postal_code': postalCode,
      'street': street,
      'number': number,
      'complement': complement,
      'neighborhood': neighborhood,
      'city': city,
      'state': state,
      'country': country,
      'profession': profession,
      'avatar': avatar,
      'income': income,
    };
  }
  
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
