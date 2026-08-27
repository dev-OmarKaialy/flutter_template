import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/product/data/models/product_id_model.dart';
import 'package:template/features/product/domain/repositories/product_repository.dart';

import '../../../../core/unified_api/error/failure.dart';
import '../../../../core/usecase/usecase.dart';

class ProductIdParams {
  final int id;

  const ProductIdParams({required this.id});
}

@injectable
class GetProductByIdUsecase implements UseCase<ProductIdModel, ProductIdParams> {
  final ProductRepository repo;

  GetProductByIdUsecase({required this.repo});

  @override
  Future<Either<Failure, ProductIdModel>> call(ProductIdParams params) async {
    return await repo.getProductById(params.id);
  }
}
