import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/product/data/models/product_model.dart';
import 'package:template/features/product/domain/repositories/product_repository.dart';

import '../../../../core/unified_api/error/failure.dart';
import '../../../../core/usecase/usecase.dart';

class SearchProductsParams {
  final String query;

  const SearchProductsParams({required this.query});
}

@injectable
class SearchProductsUsecase implements UseCase<ProductModel, SearchProductsParams> {
  final ProductRepository repo;

  SearchProductsUsecase({required this.repo});

  @override
  Future<Either<Failure, ProductModel>> call(SearchProductsParams params) async {
    return await repo.searchProducts(params.query);
  }
}
