// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:template/core/usecase/usecase.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/product/data/models/add_product_model.dart';
import 'package:template/features/product/data/models/delete_product_model.dart';
import 'package:template/features/product/data/models/product_id_model.dart';
import 'package:template/features/product/data/models/product_model.dart';
import 'package:template/features/product/data/models/update_product_model.dart';
import 'package:template/features/product/domain/usecases/add_product_usecase.dart';
import 'package:template/features/product/domain/usecases/delete_product_usecase.dart';
import 'package:template/features/product/domain/usecases/get_product_by_id_usecase.dart';
import 'package:template/features/product/domain/usecases/get_products_usecase.dart';
import 'package:template/features/product/domain/usecases/search_products_usecase.dart';
import 'package:template/features/product/domain/usecases/update_product_usecase.dart';

part 'product_event.dart';
part 'product_state.dart';

@lazySingleton
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductsUsecase getProductsUsecase;
  final GetProductByIdUsecase getProductByIdUsecase;
  final SearchProductsUsecase searchProductsUsecase;
  final AddProductUsecase addProductUsecase;
  final UpdateProductUsecase updateProductUsecase;
  final DeleteProductUsecase deleteProductUsecase;

  ProductBloc(
    this.getProductsUsecase,
    this.getProductByIdUsecase,
    this.searchProductsUsecase,
    this.addProductUsecase,
    this.updateProductUsecase,
    this.deleteProductUsecase,
  ) : super(ProductState()) {
    on<GetProductsEvent>((event, emit) async {
      emit(state.copyWith(getProductsStatus: RequestStatus.loading));
      final result = await getProductsUsecase(NoParams());
      result.fold(
        (left) {
          emit(state.copyWith(getProductsStatus: RequestStatus.failed));
        },
        (right) {
          emit(
            state.copyWith(
              getProductsStatus: RequestStatus.success,
              products: right.products,
            ),
          );
        },
      );
    });

    on<GetProductByIdEvent>((event, emit) async {
      emit(state.copyWith(getProductByIdStatus: RequestStatus.loading));
      final result = await getProductByIdUsecase(ProductIdParams(id: event.id));
      result.fold(
        (left) {
          emit(state.copyWith(getProductByIdStatus: RequestStatus.failed));
        },
        (right) {
          emit(
            state.copyWith(
              getProductByIdStatus: RequestStatus.success,
              productDetail: right,
            ),
          );
        },
      );
    });

    on<SearchProductsEvent>((event, emit) async {
      final query = event.query.trim();
      if (query.isEmpty) {
        add(GetProductsEvent());
        return;
      }
      emit(state.copyWith(getProductsStatus: RequestStatus.loading));
      final result = await searchProductsUsecase(SearchProductsParams(query: query));
      result.fold(
        (left) {
          emit(state.copyWith(getProductsStatus: RequestStatus.failed));
        },
        (right) {
          emit(
            state.copyWith(
              getProductsStatus: RequestStatus.success,
              products: right.products,
            ),
          );
        },
      );
    });

    on<AddProductEvent>((event, emit) async {
      emit(state.copyWith(addProductStatus: RequestStatus.loading));
      final result = await addProductUsecase(
        AddProductParams(
          title: event.title,
          price: event.price,
          description: event.description,
          category: event.category,
        ),
      );
      result.fold(
        (left) {
          emit(state.copyWith(addProductStatus: RequestStatus.failed));
        },
        (right) {
          emit(
            state.copyWith(
              addProductStatus: RequestStatus.success,
              addedProduct: right,
            ),
          );
        },
      );
    });

    on<UpdateProductEvent>((event, emit) async {
      emit(state.copyWith(updateProductStatus: RequestStatus.loading));
      final result = await updateProductUsecase(
        UpdateProductParams(
          id: event.id,
          title: event.title,
          price: event.price,
        ),
      );
      result.fold(
        (left) {
          emit(state.copyWith(updateProductStatus: RequestStatus.failed));
        },
        (right) {
          emit(
            state.copyWith(
              updateProductStatus: RequestStatus.success,
              updatedProduct: right,
            ),
          );
        },
      );
    });

    on<DeleteProductEvent>((event, emit) async {
      emit(state.copyWith(deleteProductStatus: RequestStatus.loading));
      final result = await deleteProductUsecase(DeleteProductParams(id: event.id));
      result.fold(
        (left) {
          emit(state.copyWith(deleteProductStatus: RequestStatus.failed));
        },
        (right) {
          emit(
            state.copyWith(
              deleteProductStatus: RequestStatus.success,
              deletedProduct: right,
              products: state.products.where((p) => p.id != event.id).toList(),
            ),
          );
        },
      );
    });
  }
}
