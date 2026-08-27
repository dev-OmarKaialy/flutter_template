import 'package:dartz/dartz.dart';

import '../../../../core/unified_api/error/failure.dart';
import '../../data/models/add_product_model.dart';
import '../../data/models/delete_product_model.dart';
import '../../data/models/product_id_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/update_product_model.dart';

abstract class ProductRepository {
  Future<Either<Failure, ProductModel>> getProducts();
  Future<Either<Failure, ProductIdModel>> getProductById(int id);
  Future<Either<Failure, ProductModel>> searchProducts(String query);
  Future<Either<Failure, AddProductModel>> addProduct({
    required String title,
    required double price,
    required String description,
    required String category,
  });
  Future<Either<Failure, UpdateProductModel>> updateProduct({
    required int id,
    required String title,
    required double price,
  });
  Future<Either<Failure, DeleteProductModel>> deleteProduct(int id);
}
