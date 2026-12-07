import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/storage/preferences_service.dart';
import 'package:basket_run/core/storage/secure_storage_service.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/auth/data/datasources/address_local_data_source.dart';
import 'package:basket_run/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:basket_run/features/auth/data/repositories/address_repository_impl.dart';
import 'package:basket_run/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:basket_run/features/auth/domain/repositories/address_repository.dart';
import 'package:basket_run/features/auth/domain/repositories/auth_repository.dart';
import 'package:basket_run/features/auth/domain/usecases/delete_address.dart';
import 'package:basket_run/features/auth/domain/usecases/get_current_user.dart';
import 'package:basket_run/features/auth/domain/usecases/save_address.dart';
import 'package:basket_run/features/auth/domain/usecases/send_phone_otp.dart';
import 'package:basket_run/features/auth/domain/usecases/set_default_address.dart';
import 'package:basket_run/features/auth/domain/usecases/sign_in_demo.dart';
import 'package:basket_run/features/auth/domain/usecases/sign_out.dart';
import 'package:basket_run/features/auth/domain/usecases/update_profile.dart';
import 'package:basket_run/features/auth/domain/usecases/verify_phone_otp.dart';
import 'package:basket_run/features/auth/domain/usecases/watch_addresses.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_bloc.dart';
import 'package:basket_run/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

void registerAuthFeature(GetIt sl) {
  // Data sources
  sl
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(
        db: sl<Database>(),
        secureStorage: sl<SecureStorageService>(),
        clock: sl<Clock>(),
        uuid: sl<Uuid>(),
      ),
    )
    ..registerLazySingleton<AddressLocalDataSource>(
      () => AddressLocalDataSourceImpl(
        db: sl<Database>(),
        changeNotifier: sl<DbChangeNotifier>(),
        clock: sl<Clock>(),
        uuid: sl<Uuid>(),
      ),
    )
    // Repositories
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl<AuthLocalDataSource>()),
    )
    ..registerLazySingleton<AddressRepository>(
      () => AddressRepositoryImpl(sl<AddressLocalDataSource>()),
    )
    // Use cases
    ..registerLazySingleton(() => GetCurrentUser(sl<AuthRepository>()))
    ..registerLazySingleton(() => SendPhoneOtp(sl<AuthRepository>()))
    ..registerLazySingleton(() => VerifyPhoneOtp(sl<AuthRepository>()))
    ..registerLazySingleton(() => SignInDemo(sl<AuthRepository>()))
    ..registerLazySingleton(() => UpdateProfile(sl<AuthRepository>()))
    ..registerLazySingleton(() => SignOut(sl<AuthRepository>()))
    ..registerLazySingleton(() => WatchAddresses(sl<AddressRepository>()))
    ..registerLazySingleton(() => SaveAddress(sl<AddressRepository>()))
    ..registerLazySingleton(() => SetDefaultAddress(sl<AddressRepository>()))
    ..registerLazySingleton(() => DeleteAddress(sl<AddressRepository>()))
    // Blocs / Cubits
    ..registerLazySingleton<AuthCubit>(
      () => AuthCubit(
        getCurrentUser: sl<GetCurrentUser>(),
        signInDemo: sl<SignInDemo>(),
        signOut: sl<SignOut>(),
        prefs: sl<PreferencesService>(),
      ),
    )
    ..registerFactory<LoginBloc>(
      () => LoginBloc(
        sendPhoneOtp: sl<SendPhoneOtp>(),
        verifyPhoneOtp: sl<VerifyPhoneOtp>(),
        signInDemo: sl<SignInDemo>(),
      ),
    )
    ..registerFactory<AddressBookBloc>(
      () => AddressBookBloc(
        watchAddresses: sl<WatchAddresses>(),
        saveAddress: sl<SaveAddress>(),
        setDefaultAddress: sl<SetDefaultAddress>(),
        deleteAddress: sl<DeleteAddress>(),
      ),
    );
}
