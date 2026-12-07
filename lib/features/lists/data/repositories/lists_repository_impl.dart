import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/guard.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/lists/data/datasources/lists_local_data_source.dart';
import 'package:basket_run/features/lists/domain/entities/shopping_list.dart';
import 'package:basket_run/features/lists/domain/repositories/lists_repository.dart';

final class ListsRepositoryImpl implements ListsRepository {
  const ListsRepositoryImpl(this._local);

  final ListsLocalDataSource _local;

  @override
  Stream<Result<List<ShoppingList>>> watchLists() {
    return _local
        .watchLists()
        .map<Result<List<ShoppingList>>>(
          (models) => Ok(models.map((m) => m.toEntity()).toList()),
        )
        .handleError(
          (_) => const Err<List<ShoppingList>>(
            CacheFailure('Unable to load shopping lists.'),
          ),
        );
  }

  @override
  Future<Result<ShoppingList>> createList({
    required String name,
    required String icon,
  }) => guard(() async {
    final model = await _local.createList(name: name, icon: icon);
    return model.toEntity();
  });

  @override
  Future<Result<void>> deleteList(String listId) =>
      guard(() => _local.deleteList(listId));

  @override
  Future<Result<void>> updateItemSubstitution({
    required String itemId,
    required String substitutionPref,
  }) => guard(
    () => _local.updateItemSubstitution(
      itemId: itemId,
      substitutionPref: substitutionPref,
    ),
  );

  @override
  Future<Result<int>> addListToCart(String listId) =>
      guard(() => _local.addListToCart(listId));
}
