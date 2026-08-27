// To parse this JSON data, do
//
//     final addProductModel = addProductModelFromJson(jsonString);

import 'dart:convert';

AddProductModel addProductModelFromJson(String str) => AddProductModel.fromJson(json.decode(str));

String addProductModelToJson(AddProductModel data) => json.encode(data.toJson());

class AddProductModel {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;

  AddProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
  });

  AddProductModel copyWith({
    int? id,
    String? title,
    double? price,
    String? description,
    String? category,
  }) =>
      AddProductModel(
        id: id ?? this.id,
        title: title ?? this.title,
        price: price ?? this.price,
        description: description ?? this.description,
        category: category ?? this.category,
      );

  factory AddProductModel.fromJson(Map<String, dynamic> json) => AddProductModel(
        id: json["id"],
        title: json["title"],
        price: json["price"]?.toDouble(),
        description: json["description"],
        category: json["category"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "price": price,
        "description": description,
        "category": category,
      };
}
