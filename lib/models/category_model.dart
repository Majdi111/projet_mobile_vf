import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final String image;
  final IconData icon;
  final List<Color> gradient;
  final String description;

  CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    required this.icon,
    required this.gradient,
    this.description = '',
  });

  factory CategoryModel.fromMap(Map<String, dynamic> data) {
    return CategoryModel(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      image: data['image'] ?? '',
      icon: data['icon'] ?? Icons.category,
      gradient: (data['gradient'] as List?)?.cast<Color>() ?? [Colors.blue],
      description: data['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'description': description,
    };
  }
}
