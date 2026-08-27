import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/product/data/models/update_product_model.dart';
import 'package:template/features/product/domain/repositories/product_repository.dart';

import '../../../../core/unified_api/error/failure.dart';
import '../../../../core/usecase/usecase.dart';

class UpdateProductParams {
  final int id;
  final String title;
  final double price;

  const UpdateProductParams({
    required this.id,
    required this.title,
    required this.price,
  });
}

@injectable
class UpdateProductUsecase implements UseCase<UpdateProductModel, UpdateProductParams> {
  final ProductRepository repo;

  UpdateProductUsecase({required this.repo});

  @override
  Future<Either<Failure, UpdateProductModel>> call(UpdateProductParams params) async {
    return await repo.updateProduct(
      id: params.id,
      title: params.title,
      price: params.price,
    );
  }
}
