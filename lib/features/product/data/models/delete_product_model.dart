// To parse this JSON data, do
//
//     final deleteProductModel = deleteProductModelFromJson(jsonString);

import 'dart:convert';

DeleteProductModel deleteProductModelFromJson(String str) =>
    DeleteProductModel.fromJson(json.decode(str));

String deleteProductModelToJson(DeleteProductModel data) => json.encode(data.toJson());

class DeleteProductModel {
  final int id;
  final String title;
  final bool isDeleted;
  final String? deletedOn;

  DeleteProductModel({
    required this.id,
    required this.title,
    required this.isDeleted,
    this.deletedOn,
  });

  DeleteProductModel copyWith({
    int? id,
    String? title,
    bool? isDeleted,
    String? deletedOn,
  }) =>
      DeleteProductModel(
        id: id ?? this.id,
        title: title ?? this.title,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedOn: deletedOn ?? this.deletedOn,
      );

  factory DeleteProductModel.fromJson(Map<String, dynamic> json) => DeleteProductModel(
        id: json["id"],
        title: json["title"] ?? '',
        isDeleted: json["isDeleted"] ?? true,
        deletedOn: json["deletedOn"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "isDeleted": isDeleted,
        "deletedOn": deletedOn,
      };
}
