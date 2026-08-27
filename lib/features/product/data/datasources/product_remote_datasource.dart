import 'package:injectable/injectable.dart';
import 'package:template/core/unified_api/api_variables.dart';
import 'package:template/core/unified_api/dio/api_client.dart';
import 'package:template/core/unified_api/error/api_handeler_manager.dart';
import 'package:template/core/utils/type_defs.dart';

import '../models/add_product_model.dart';
import '../models/delete_product_model.dart';
import '../models/product_id_model.dart';
import '../models/product_model.dart';
import '../models/update_product_model.dart';

abstract class RemoteProductDatasource {
  Future<ProductModel> getProducts();
  Future<ProductIdModel> getProductById(int id);
  Future<ProductModel> searchProducts(String query);
  Future<AddProductModel> addProduct(BodyMap body);
  Future<UpdateProductModel> updateProduct(int id, BodyMap body);
  Future<DeleteProductModel> deleteProduct(int id);
}

@Injectable(as: RemoteProductDatasource)
class RemoteProductDatasourceImpl with HandlingApiManager implements RemoteProductDatasource {
  final ApiClient dio;

  RemoteProductDatasourceImpl({required this.dio});

  @override
  Future<ProductModel> getProducts() async {
    return wrapHandlingApi(
      tryCall: () async {
        return await dio.get(ApiVariables().getProductsUri());
      },
      jsonConvert: productModelFromJson,
    );
  }

  @override
  Future<ProductIdModel> getProductById(int id) async {
    return wrapHandlingApi(
      tryCall: () async {
        return await dio.get(ApiVariables().getProductByIdUri(id));
      },
      jsonConvert: productIdModelFromJson,
    );
  }

  @override
  Future<ProductModel> searchProducts(String query) async {
    return wrapHandlingApi(
      tryCall: () async {
        return await dio.get(
          ApiVariables().getProductsSearchUri(params: {'q': query}),
        );
      },
      jsonConvert: productModelFromJson,
    );
  }

  @override
  Future<AddProductModel> addProduct(BodyMap body) async {
    return wrapHandlingApi(
      tryCall: () async {
        return await dio.post(ApiVariables().addProductUri(), data: body);
      },
      jsonConvert: addProductModelFromJson,
    );
  }

  @override
  Future<UpdateProductModel> updateProduct(int id, BodyMap body) async {
    return wrapHandlingApi(
      tryCall: () async {
        return await dio.put(ApiVariables().updateProductUri(id), data: body);
      },
      jsonConvert: updateProductModelFromJson,
    );
  }

  @override
  Future<DeleteProductModel> deleteProduct(int id) async {
    return wrapHandlingApi(
      tryCall: () async {
        return await dio.delete(ApiVariables().deleteProductUri(id));
      },
      jsonConvert: deleteProductModelFromJson,
    );
  }
}
