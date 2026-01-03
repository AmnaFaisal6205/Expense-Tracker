import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetModel {
  final String? id;
  final String category;
  final double limit;
  final double spent;
  final String userId;

  BudgetModel({
    this.id,
    required this.category,
    required this.limit,
    this.spent = 0.0,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'limit': limit,
      'spent': spent,
      'userId': userId,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BudgetModel(
      id: documentId,
      category: map['category'] ?? 'General',
      limit: (map['limit'] as num).toDouble(),
      spent: (map['spent'] as num).toDouble(),
      userId: map['userId'] ?? '',
    );
  }
}