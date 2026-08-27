part of 'product_bloc.dart';

@immutable
abstract class ProductEvent {}

class GetProductsEvent extends ProductEvent {}

class GetProductByIdEvent extends ProductEvent {
  final int id;

  GetProductByIdEvent({required this.id});
}

class SearchProductsEvent extends ProductEvent {
  final String query;

  SearchProductsEvent({required this.query});
}

class AddProductEvent extends ProductEvent {
  final String title;
  final double price;
  final String description;
  final String category;

  AddProductEvent({
    required this.title,
    required this.price,
    required this.description,
    required this.category,
  });
}

class UpdateProductEvent extends ProductEvent {
  final int id;
  final String title;
  final double price;

  UpdateProductEvent({
    required this.id,
    required this.title,
    required this.price,
  });
}

class DeleteProductEvent extends ProductEvent {
  final int id;

  DeleteProductEvent({required this.id});
}
