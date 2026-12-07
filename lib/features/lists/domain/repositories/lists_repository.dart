import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/lists/domain/entities/shopping_list.dart';

abstract interface class ListsRepository {
  Stream<Result<List<ShoppingList>>> watchLists();
  Future<Result<ShoppingList>> createList({
    required String name,
    required String icon,
  });
  Future<Result<void>> deleteList(String listId);
  Future<Result<void>> updateItemSubstitution({
    required String itemId,
    required String substitutionPref,
  });
  Future<Result<int>> addListToCart(String listId);
}
