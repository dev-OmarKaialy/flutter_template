import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/product/data/models/delete_product_model.dart';
import 'package:template/features/product/domain/repositories/product_repository.dart';

import '../../../../core/unified_api/error/failure.dart';
import '../../../../core/usecase/usecase.dart';

class DeleteProductParams {
  final int id;

  const DeleteProductParams({required this.id});
}

@injectable
class DeleteProductUsecase implements UseCase<DeleteProductModel, DeleteProductParams> {
  final ProductRepository repo;

  DeleteProductUsecase({required this.repo});

  @override
  Future<Either<Failure, DeleteProductModel>> call(DeleteProductParams params) async {
    return await repo.deleteProduct(params.id);
  }
}
