// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'product_bloc.dart';

class ProductState {
  final RequestStatus getProductsStatus;
  final List<Product> products;
  final RequestStatus getProductByIdStatus;
  final ProductIdModel? productDetail;
  final RequestStatus addProductStatus;
  final AddProductModel? addedProduct;
  final RequestStatus updateProductStatus;
  final UpdateProductModel? updatedProduct;
  final RequestStatus deleteProductStatus;
  final DeleteProductModel? deletedProduct;

  ProductState({
    this.getProductsStatus = RequestStatus.init,
    this.products = const [],
    this.getProductByIdStatus = RequestStatus.init,
    this.productDetail,
    this.addProductStatus = RequestStatus.init,
    this.addedProduct,
    this.updateProductStatus = RequestStatus.init,
    this.updatedProduct,
    this.deleteProductStatus = RequestStatus.init,
    this.deletedProduct,
  });

  ProductState copyWith({
    RequestStatus? getProductsStatus,
    List<Product>? products,
    RequestStatus? getProductByIdStatus,
    ProductIdModel? productDetail,
    RequestStatus? addProductStatus,
    AddProductModel? addedProduct,
    RequestStatus? updateProductStatus,
    UpdateProductModel? updatedProduct,
    RequestStatus? deleteProductStatus,
    DeleteProductModel? deletedProduct,
  }) {
    return ProductState(
      getProductsStatus: getProductsStatus ?? this.getProductsStatus,
      products: products ?? this.products,
      getProductByIdStatus: getProductByIdStatus ?? this.getProductByIdStatus,
      productDetail: productDetail ?? this.productDetail,
      addProductStatus: addProductStatus ?? this.addProductStatus,
      addedProduct: addedProduct ?? this.addedProduct,
      updateProductStatus: updateProductStatus ?? this.updateProductStatus,
      updatedProduct: updatedProduct ?? this.updatedProduct,
      deleteProductStatus: deleteProductStatus ?? this.deleteProductStatus,
      deletedProduct: deletedProduct ?? this.deletedProduct,
    );
  }
}
