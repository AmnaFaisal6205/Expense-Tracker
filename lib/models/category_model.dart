import 'package:flutter/material.dart';

class CategoryModel {
  final int? id;
  final String userId;
  final String name;
  final String icon;
  final int color;

  CategoryModel({
    this.id,
    required this.userId,
    required this.name,
    required this.icon,
    required this.color,
  });

  Color get colorValue => Color(color);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'icon': icon,
      'color': color,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      userId: map['userId'] as String,
      name: map['name'] as String,
      icon: map['icon'] as String,
      color: map['color'] as int,
    );
  }

  CategoryModel copyWith({
    int? id,
    String? userId,
    String? name,
    String? icon,
    int? color,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }

  /// Get default categories for a user
  static List<CategoryModel> defaultCategories(String userId) {
    return [
      CategoryModel(
        userId: userId,
        name: 'Food',
        icon: '🍔',
        color: 0xFFFF6B6B,
      ),
      CategoryModel(
        userId: userId,
        name: 'Transport',
        icon: '🚗',
        color: 0xFF4ECDC4,
      ),
      CategoryModel(
        userId: userId,
        name: 'Shopping',
        icon: '🛍️',
        color: 0xFFFFE66D,
      ),
      CategoryModel(
        userId: userId,
        name: 'Entertainment',
        icon: '🎮',
        color: 0xFF95E1D3,
      ),
      CategoryModel(
        userId: userId,
        name: 'Bills',
        icon: '💡',
        color: 0xFFF38181,
      ),
      CategoryModel(
        userId: userId,
        name: 'Health',
        icon: '🏥',
        color: 0xFFAA96DA,
      ),
      CategoryModel(
        userId: userId,
        name: 'Education',
        icon: '📚',
        color: 0xFFFCBF49,
      ),
      CategoryModel(
        userId: userId,
        name: 'Other',
        icon: '📌',
        color: 0xFF95A99C,
      ),
    ];
  }

  @override
  String toString() {
    return 'Category(id: $id, name: $name, icon: $icon)';
  }
}