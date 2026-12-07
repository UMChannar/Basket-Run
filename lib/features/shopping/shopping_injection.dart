import 'package:basket_run/features/shopping/data/datasources/shopping_local_data_source.dart';
import 'package:basket_run/features/shopping/data/repositories/shopping_repository_impl.dart';
import 'package:basket_run/features/shopping/domain/repositories/shopping_repository.dart';
import 'package:basket_run/features/shopping/domain/usecases/find_product_by_barcode.dart';
import 'package:basket_run/features/shopping/domain/usecases/get_categories.dart';
import 'package:basket_run/features/shopping/domain/usecases/get_product_by_id.dart';
import 'package:basket_run/features/shopping/domain/usecases/get_products.dart';
import 'package:basket_run/features/shopping/domain/usecases/search_products.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_bloc.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_detail_cubit.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_search_bloc.dart';
import 'package:basket_run/features/shopping/presentation/bloc/shop_home_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite/sqflite.dart';

void registerShoppingFeature(GetIt sl) {
  sl
    // Data source & repository
    ..registerLazySingleton<ShoppingLocalDataSource>(
      () => ShoppingLocalDataSourceImpl(db: sl<Database>()),
    )
    ..registerLazySingleton<ShoppingRepository>(
      () => ShoppingRepositoryImpl(sl<ShoppingLocalDataSource>()),
    )
    // Use cases
    ..registerLazySingleton(() => GetCategories(sl<ShoppingRepository>()))
    ..registerLazySingleton(() => GetProducts(sl<ShoppingRepository>()))
    ..registerLazySingleton(() => SearchProducts(sl<ShoppingRepository>()))
    ..registerLazySingleton(() => GetProductById(sl<ShoppingRepository>()))
    ..registerLazySingleton(
      () => FindProductByBarcode(sl<ShoppingRepository>()),
    )
    // Blocs / Cubits
    ..registerFactory<ShopHomeBloc>(
      () => ShopHomeBloc(
        getCategories: sl<GetCategories>(),
        getProducts: sl<GetProducts>(),
      ),
    )
    ..registerFactory<ProductSearchBloc>(
      () => ProductSearchBloc(searchProducts: sl<SearchProducts>()),
    )
    ..registerFactory<ProductDetailCubit>(
      () => ProductDetailCubit(getProductById: sl<GetProductById>()),
    )
    ..registerFactory<BarcodeScannerBloc>(
      () =>
          BarcodeScannerBloc(findProductByBarcode: sl<FindProductByBarcode>()),
    );
}
