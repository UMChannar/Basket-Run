import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/shopping/domain/entities/category.dart';
import 'package:basket_run/features/shopping/domain/repositories/shopping_repository.dart';

class GetCategories implements UseCase<List<Category>, NoParams> {
  const GetCategories(this._repository);

  final ShoppingRepository _repository;

  @override
  Future<Result<List<Category>>> call(NoParams params) =>
      _repository.getCategories();
}
