import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/support/data/datasources/support_local_data_source.dart';
import 'package:basket_run/features/support/data/repositories/support_repository_impl.dart';
import 'package:basket_run/features/support/domain/repositories/support_repository.dart';
import 'package:basket_run/features/support/domain/usecases/support_usecases.dart';
import 'package:basket_run/features/support/presentation/bloc/support_chat_bloc.dart';
import 'package:basket_run/features/tracking/domain/usecases/orders_usecases.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

void registerSupportFeature(GetIt sl) {
  sl
    ..registerLazySingleton<SupportLocalDataSource>(
      () => SupportLocalDataSourceImpl(
        db: sl<Database>(),
        changeNotifier: sl<DbChangeNotifier>(),
        clock: sl<Clock>(),
        uuid: sl<Uuid>(),
      ),
    )
    ..registerLazySingleton<SupportRepository>(
      () => SupportRepositoryImpl(sl<SupportLocalDataSource>()),
    )
    ..registerLazySingleton(() => WatchSupportMessages(sl<SupportRepository>()))
    ..registerLazySingleton(() => SendSupportPrompt(sl<SupportRepository>()))
    ..registerFactory<SupportChatBloc>(
      () => SupportChatBloc(
        watchMessages: sl<WatchSupportMessages>(),
        sendPrompt: sl<SendSupportPrompt>(),
        getLatestActiveOrder: sl<GetLatestActiveOrder>(),
      ),
    );
}
