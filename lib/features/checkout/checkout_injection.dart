import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/checkout/data/datasources/cart_local_data_source.dart';
import 'package:basket_run/features/checkout/data/repositories/cart_repository_impl.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';
import 'package:basket_run/features/checkout/domain/services/delivery_slot_service.dart';
import 'package:basket_run/features/checkout/domain/usecases/add_to_cart.dart';
import 'package:basket_run/features/checkout/domain/usecases/clear_cart.dart';
import 'package:basket_run/features/checkout/domain/usecases/place_order.dart';
import 'package:basket_run/features/checkout/domain/usecases/remove_cart_item.dart';
import 'package:basket_run/features/checkout/domain/usecases/update_cart_item_qty.dart';
import 'package:basket_run/features/checkout/domain/usecases/update_cart_substitution.dart';
import 'package:basket_run/features/checkout/domain/usecases/watch_cart.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_bloc.dart';
import 'package:basket_run/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:basket_run/features/checkout/presentation/bloc/slot_picker_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

void registerCheckoutFeature(GetIt sl) {
  sl
    // Services
    ..registerLazySingleton(() => DeliverySlotService(sl<Clock>()))
    // Data source & repository
    ..registerLazySingleton<CartLocalDataSource>(
      () => CartLocalDataSourceImpl(
        db: sl<Database>(),
        changeNotifier: sl<DbChangeNotifier>(),
        clock: sl<Clock>(),
        uuid: sl<Uuid>(),
      ),
    )
    ..registerLazySingleton<CartRepository>(
      () => CartRepositoryImpl(sl<CartLocalDataSource>()),
    )
    // Use cases
    ..registerLazySingleton(() => WatchCart(sl<CartRepository>()))
    ..registerLazySingleton(() => AddToCart(sl<CartRepository>()))
    ..registerLazySingleton(() => UpdateCartItemQty(sl<CartRepository>()))
    ..registerLazySingleton(() => UpdateCartSubstitution(sl<CartRepository>()))
    ..registerLazySingleton(() => RemoveCartItem(sl<CartRepository>()))
    ..registerLazySingleton(() => ClearCart(sl<CartRepository>()))
    ..registerLazySingleton(() => PlaceOrder(sl<CartRepository>()))
    // Blocs / Cubits
    ..registerFactory<CartBloc>(
      () => CartBloc(
        watchCart: sl<WatchCart>(),
        addToCart: sl<AddToCart>(),
        updateCartItemQty: sl<UpdateCartItemQty>(),
        updateCartSubstitution: sl<UpdateCartSubstitution>(),
        removeCartItem: sl<RemoveCartItem>(),
        clearCart: sl<ClearCart>(),
      ),
    )
    ..registerFactory<SlotPickerCubit>(
      () => SlotPickerCubit(sl<DeliverySlotService>()),
    )
    ..registerFactory<CheckoutBloc>(
      () => CheckoutBloc(placeOrder: sl<PlaceOrder>()),
    );
}
