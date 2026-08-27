import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/product/data/models/product_model.dart';
import 'package:template/features/product/domain/repositories/product_repository.dart';

import '../../../../core/unified_api/error/failure.dart';
import '../../../../core/usecase/usecase.dart';

@injectable
class GetProductsUsecase implements UseCase<ProductModel, NoParams> {
  final ProductRepository repo;

  GetProductsUsecase({required this.repo});

  @override
  Future<Either<Failure, ProductModel>> call(NoParams params) async {
    return await repo.getProducts();
  }
}
