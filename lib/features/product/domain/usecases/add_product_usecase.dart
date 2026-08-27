import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:template/features/product/data/models/add_product_model.dart';
import 'package:template/features/product/domain/repositories/product_repository.dart';

import '../../../../core/unified_api/error/failure.dart';
import '../../../../core/usecase/usecase.dart';

class AddProductParams {
  final String title;
  final double price;
  final String description;
  final String category;

  const AddProductParams({
    required this.title,
    required this.price,
    required this.description,
    required this.category,
  });
}

@injectable
class AddProductUsecase implements UseCase<AddProductModel, AddProductParams> {
  final ProductRepository repo;

  AddProductUsecase({required this.repo});

  @override
  Future<Either<Failure, AddProductModel>> call(AddProductParams params) async {
    return await repo.addProduct(
      title: params.title,
      price: params.price,
      description: params.description,
      category: params.category,
    );
  }
}
