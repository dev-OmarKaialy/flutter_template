// To parse this JSON data, do
//
//     final updateProductModel = updateProductModelFromJson(jsonString);

import 'dart:convert';

UpdateProductModel updateProductModelFromJson(String str) =>
    UpdateProductModel.fromJson(json.decode(str));

String updateProductModelToJson(UpdateProductModel data) => json.encode(data.toJson());

class UpdateProductModel {
  final int id;
  final String title;
  final double price;
  final double discountPercentage;
  final int stock;
  final double rating;
  final List<String> images;
  final String thumbnail;
  final String description;
  final String brand;
  final String category;

  UpdateProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.discountPercentage,
    required this.stock,
    required this.rating,
    required this.images,
    required this.thumbnail,
    required this.description,
    required this.brand,
    required this.category,
  });

  UpdateProductModel copyWith({
    int? id,
    String? title,
    double? price,
    double? discountPercentage,
    int? stock,
    double? rating,
    List<String>? images,
    String? thumbnail,
    String? description,
    String? brand,
    String? category,
  }) =>
      UpdateProductModel(
        id: id ?? this.id,
        title: title ?? this.title,
        price: price ?? this.price,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        stock: stock ?? this.stock,
        rating: rating ?? this.rating,
        images: images ?? this.images,
        thumbnail: thumbnail ?? this.thumbnail,
        description: description ?? this.description,
        brand: brand ?? this.brand,
        category: category ?? this.category,
      );

  factory UpdateProductModel.fromJson(Map<String, dynamic> json) => UpdateProductModel(
        id: json["id"],
        title: json["title"],
        price: json["price"]?.toDouble(),
        discountPercentage: json["discountPercentage"]?.toDouble() ?? 0,
        stock: json["stock"] ?? 0,
        rating: json["rating"]?.toDouble() ?? 0,
        images: json["images"] == null
            ? []
            : List<String>.from(json["images"].map((x) => x)),
        thumbnail: json["thumbnail"] ?? '',
        description: json["description"] ?? '',
        brand: json["brand"] ?? '',
        category: json["category"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "price": price,
        "discountPercentage": discountPercentage,
        "stock": stock,
        "rating": rating,
        "images": List<dynamic>.from(images.map((x) => x)),
        "thumbnail": thumbnail,
        "description": description,
        "brand": brand,
        "category": category,
      };
}
