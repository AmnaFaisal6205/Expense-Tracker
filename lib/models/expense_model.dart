import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final String userId;
  final String description; // Required for detail screen
  final String currency;    // Required for expense card

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.userId,
    this.description = "",
    this.currency = "\$", // Default value to prevent null crashes
  });

  factory ExpenseModel.fromSnapshot(DocumentSnapshot snap) {
    var data = snap.data() as Map<String, dynamic>?;

    return ExpenseModel(
      id: snap.id,
      title: data?['title'] ?? 'Untitled',
      amount: (data?['amount'] ?? 0.0).toDouble(),
      date: (data?['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      category: data?['category'] ?? 'General',
      userId: data?['userId'] ?? '',
      description: data?['description'] ?? '',
      currency: data?['currency'] ?? '\$', // Safe mapping
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'date': date,
      'category': category,
      'userId': userId,
      'description': description,
      'currency': currency,
    };
  }
}