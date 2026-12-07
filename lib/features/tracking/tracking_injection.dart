import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/tracking/data/datasources/orders_local_data_source.dart';
import 'package:basket_run/features/tracking/data/repositories/orders_repository_impl.dart';
import 'package:basket_run/features/tracking/domain/repositories/orders_repository.dart';
import 'package:basket_run/features/tracking/domain/usecases/orders_usecases.dart';
import 'package:basket_run/features/tracking/presentation/bloc/orders_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

void registerTrackingFeature(GetIt sl) {
  sl
    ..registerLazySingleton<OrdersLocalDataSource>(
      () => OrdersLocalDataSourceImpl(
        db: sl<Database>(),
        changeNotifier: sl<DbChangeNotifier>(),
        clock: sl<Clock>(),
        uuid: sl<Uuid>(),
      ),
    )
    ..registerLazySingleton<OrdersRepository>(
      () => OrdersRepositoryImpl(sl<OrdersLocalDataSource>()),
    )
    ..registerLazySingleton(() => WatchOrders(sl<OrdersRepository>()))
    ..registerLazySingleton(() => GetLatestActiveOrder(sl<OrdersRepository>()))
    ..registerLazySingleton(() => AdvanceOrderStatus(sl<OrdersRepository>()))
    ..registerLazySingleton(() => ReorderPastOrder(sl<OrdersRepository>()))
    ..registerFactory<OrdersBloc>(
      () => OrdersBloc(
        watchOrders: sl<WatchOrders>(),
        advanceOrderStatus: sl<AdvanceOrderStatus>(),
        reorderPastOrder: sl<ReorderPastOrder>(),
      ),
    );
}
