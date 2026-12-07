import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/lists/domain/entities/shopping_list.dart';
import 'package:basket_run/features/lists/domain/repositories/lists_repository.dart';

class WatchShoppingLists
    implements StreamUseCase<List<ShoppingList>, NoParams> {
  const WatchShoppingLists(this._repository);

  final ListsRepository _repository;

  @override
  Stream<Result<List<ShoppingList>>> call(NoParams params) =>
      _repository.watchLists();
}

class CreateShoppingList
    implements UseCase<ShoppingList, ({String name, String icon})> {
  const CreateShoppingList(this._repository);

  final ListsRepository _repository;

  @override
  Future<Result<ShoppingList>> call(({String name, String icon}) params) =>
      _repository.createList(name: params.name, icon: params.icon);
}

class DeleteShoppingList implements UseCase<void, String> {
  const DeleteShoppingList(this._repository);

  final ListsRepository _repository;

  @override
  Future<Result<void>> call(String listId) => _repository.deleteList(listId);
}

class UpdateListItemSubstitution
    implements UseCase<void, ({String itemId, String substitutionPref})> {
  const UpdateListItemSubstitution(this._repository);

  final ListsRepository _repository;

  @override
  Future<Result<void>> call(
    ({String itemId, String substitutionPref}) params,
  ) => _repository.updateItemSubstitution(
    itemId: params.itemId,
    substitutionPref: params.substitutionPref,
  );
}

class AddListToCart implements UseCase<int, String> {
  const AddListToCart(this._repository);

  final ListsRepository _repository;

  @override
  Future<Result<int>> call(String listId) => _repository.addListToCart(listId);
}
