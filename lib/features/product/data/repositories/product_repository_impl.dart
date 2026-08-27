import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:template/core/unified_api/error/error_handeler.dart';
import 'package:template/core/unified_api/error/failure.dart';

import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/add_product_model.dart';
import '../models/delete_product_model.dart';
import '../models/product_id_model.dart';
import '../models/product_model.dart';
import '../models/update_product_model.dart';

@Injectable(as: ProductRepository)
class ProductRepositoryImpl with HandlingException implements ProductRepository {
  final RemoteProductDatasource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ProductModel>> getProducts() {
    return wrapHandling(
      tryCall: () async {
        return await remoteDataSource.getProducts();
      },
    );
  }

  @override
  Future<Either<Failure, ProductIdModel>> getProductById(int id) {
    return wrapHandling(
      tryCall: () async {
        return await remoteDataSource.getProductById(id);
      },
    );
  }

  @override
  Future<Either<Failure, ProductModel>> searchProducts(String query) {
    return wrapHandling(
      tryCall: () async {
        return await remoteDataSource.searchProducts(query);
      },
    );
  }

  @override
  Future<Either<Failure, AddProductModel>> addProduct({
    required String title,
    required double price,
    required String description,
    required String category,
  }) {
    return wrapHandling(
      tryCall: () async {
        return await remoteDataSource.addProduct({
          'title': title,
          'price': price,
          'description': description,
          'category': category,
        });
      },
    );
  }

  @override
  Future<Either<Failure, UpdateProductModel>> updateProduct({
    required int id,
    required String title,
    required double price,
  }) {
    return wrapHandling(
      tryCall: () async {
        return await remoteDataSource.updateProduct(id, {
          'title': title,
          'price': price,
        });
      },
    );
  }

  @override
  Future<Either<Failure, DeleteProductModel>> deleteProduct(int id) {
    return wrapHandling(
      tryCall: () async {
        return await remoteDataSource.deleteProduct(id);
      },
    );
  }
}
