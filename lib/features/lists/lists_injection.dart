import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/lists/data/datasources/lists_local_data_source.dart';
import 'package:basket_run/features/lists/data/repositories/lists_repository_impl.dart';
import 'package:basket_run/features/lists/domain/repositories/lists_repository.dart';
import 'package:basket_run/features/lists/domain/usecases/shopping_list_usecases.dart';
import 'package:basket_run/features/lists/presentation/bloc/shopping_lists_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

void registerListsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<ListsLocalDataSource>(
      () => ListsLocalDataSourceImpl(
        db: sl<Database>(),
        changeNotifier: sl<DbChangeNotifier>(),
        clock: sl<Clock>(),
        uuid: sl<Uuid>(),
      ),
    )
    ..registerLazySingleton<ListsRepository>(
      () => ListsRepositoryImpl(sl<ListsLocalDataSource>()),
    )
    ..registerLazySingleton(() => WatchShoppingLists(sl<ListsRepository>()))
    ..registerLazySingleton(() => CreateShoppingList(sl<ListsRepository>()))
    ..registerLazySingleton(() => DeleteShoppingList(sl<ListsRepository>()))
    ..registerLazySingleton(
      () => UpdateListItemSubstitution(sl<ListsRepository>()),
    )
    ..registerLazySingleton(() => AddListToCart(sl<ListsRepository>()))
    ..registerFactory<ShoppingListsBloc>(
      () => ShoppingListsBloc(
        watchLists: sl<WatchShoppingLists>(),
        createList: sl<CreateShoppingList>(),
        deleteList: sl<DeleteShoppingList>(),
        updateSubstitution: sl<UpdateListItemSubstitution>(),
        addListToCart: sl<AddListToCart>(),
      ),
    );
}
