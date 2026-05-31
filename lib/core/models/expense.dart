import 'user_profile.dart';

class Expense {
  final String id;
  final String tripId;
  final double amount;
  final String? description;
  final String category;
  final String paidBy;
  final String splitType;
  final DateTime createdAt;
  final UserProfile? payer;
  final List<ExpenseParticipant>? participants;

  const Expense({
    required this.id,
    required this.tripId,
    required this.amount,
    this.description,
    required this.category,
    required this.paidBy,
    required this.splitType,
    required this.createdAt,
    this.payer,
    this.participants,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id:          json['id'] as String,
    tripId:      json['trip_id'] as String,
    amount:      (json['amount'] as num).toDouble(),
    description: json['description'] as String?,
    category:    json['category'] as String,
    paidBy:      json['paid_by'] as String,
    splitType:   json['split_type'] as String,
    createdAt:   DateTime.parse(json['created_at'] as String),
    payer:       json['profiles'] != null
        ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
        : null,
    participants: (json['expense_participants'] as List<dynamic>?)
        ?.map((p) => ExpenseParticipant.fromJson(p as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'trip_id':    tripId,
    'amount':     amount,
    'description': description,
    'category':   category,
    'paid_by':    paidBy,
    'split_type': splitType,
  };

  static const List<String> categories = [
    'food', 'travel', 'stay', 'shopping', 'activities', 'misc',
  ];

  static const List<String> splitTypes = [
    'equal', 'percentage', 'custom', 'selected',
  ];
}

class ExpenseParticipant {
  final String id;
  final String expenseId;
  final String userId;
  final double amountOwed;
  final bool isSettled;
  final UserProfile? profile;

  const ExpenseParticipant({
    required this.id,
    required this.expenseId,
    required this.userId,
    required this.amountOwed,
    this.isSettled = false,
    this.profile,
  });

  factory ExpenseParticipant.fromJson(Map<String, dynamic> json) =>
      ExpenseParticipant(
        id:          json['id'] as String,
        expenseId:   json['expense_id'] as String,
        userId:      json['user_id'] as String,
        amountOwed:  (json['amount_owed'] as num).toDouble(),
        isSettled:   (json['is_settled'] as bool?) ?? false,
        profile:     json['profiles'] != null
            ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
            : null,
      );
}

class Settlement {
  final String fromUserId;
  final String toUserId;
  final double amount;
  final UserProfile? fromUser;
  final UserProfile? toUser;

  const Settlement({
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
    this.fromUser,
    this.toUser,
  });

  factory Settlement.fromJson(Map<String, dynamic> json) => Settlement(
    fromUserId: json['from_user_id'] as String,
    toUserId:   json['to_user_id'] as String,
    amount:     (json['amount'] as num).toDouble(),
  );
}
