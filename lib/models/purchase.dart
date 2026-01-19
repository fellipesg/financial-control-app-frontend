import 'card.dart';
import 'investment.dart';

class PartnerLink {
  final int id;
  final int purchaseId;
  final String partner;
  final int pointsEarned;

  PartnerLink({
    required this.id,
    required this.purchaseId,
    required this.partner,
    required this.pointsEarned,
  });

  factory PartnerLink.fromJson(Map<String, dynamic> json) {
    return PartnerLink(
      id: json['id'],
      purchaseId: json['purchase_id'],
      partner: json['partner'],
      pointsEarned: json['points_earned'] ?? 0,
    );
  }
}

class Purchase {
  final int id;
  final int userId;
  final int cardId;
  final int? investmentId;
  final String item;
  final double totalValue;
  final double installmentValue;
  final String store;
  final int installments;
  final DateTime purchaseDate;
  final DateTime firstDueDate;
  final bool isFinished;
  final double? savedAmount;
  final Card? card;
  final Investment? investment;
  final PartnerLink? partnerLink;

  Purchase({
    required this.id,
    required this.userId,
    required this.cardId,
    this.investmentId,
    required this.item,
    required this.totalValue,
    required this.installmentValue,
    required this.store,
    required this.installments,
    required this.purchaseDate,
    required this.firstDueDate,
    required this.isFinished,
    this.savedAmount,
    this.card,
    this.investment,
    this.partnerLink,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      id: json['id'],
      userId: json['user_id'],
      cardId: json['card_id'],
      investmentId: json['investment_id'],
      item: json['item'],
      totalValue: _toDouble(json['total_value']),
      installmentValue: _toDouble(json['installment_value']),
      store: json['store'],
      installments: json['installments'],
      purchaseDate: DateTime.parse(json['purchase_date']),
      firstDueDate: DateTime.parse(json['first_due_date']),
      isFinished: json['is_finished'] ?? false,
      savedAmount: json['saved_amount'] != null ? _toDouble(json['saved_amount']) : null,
      card: json['card'] != null ? Card.fromJson(json['card']) : null,
      investment: json['investment'] != null ? Investment.fromJson(json['investment']) : null,
      partnerLink: json['partner_link'] != null ? PartnerLink.fromJson(json['partner_link']) : null,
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
      'card_id': cardId,
      'investment_id': investmentId,
      'item': item,
      'total_value': totalValue,
      'store': store,
      'installments': installments,
      'purchase_date': purchaseDate.toIso8601String().split('T')[0],
      'first_due_date': firstDueDate.toIso8601String().split('T')[0],
      if (partnerLink != null) 'partner_link': {
        'partner': partnerLink!.partner,
        'points_earned': partnerLink!.pointsEarned,
      },
    };
  }
}
