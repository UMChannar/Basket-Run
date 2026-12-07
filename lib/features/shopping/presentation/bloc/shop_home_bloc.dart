import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/shopping/domain/usecases/get_categories.dart';
import 'package:basket_run/features/shopping/domain/usecases/get_products.dart';
import 'package:basket_run/features/shopping/presentation/bloc/shop_home_event.dart';
import 'package:basket_run/features/shopping/presentation/bloc/shop_home_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ShopHomeBloc extends Bloc<ShopHomeEvent, ShopHomeState> {
  ShopHomeBloc({required this._getCategories, required this._getProducts})
    : super(const ShopHomeState()) {
    on<ShopHomeStarted>(_onLoad, transformer: restartable());
    on<ShopHomeRefreshed>(_onLoad, transformer: restartable());
  }

  final GetCategories _getCategories;
  final GetProducts _getProducts;

  Future<void> _onLoad(ShopHomeEvent event, Emitter<ShopHomeState> emit) async {
    emit(state.copyWith(status: ShopHomeStatus.loading, clearFailure: true));

    final categoriesResult = await _getCategories(const NoParams());
    final productsResult = await _getProducts(null);

    if (categoriesResult case Err(:final failure)) {
      emit(state.copyWith(status: ShopHomeStatus.failure, failure: failure));
      return;
    }
    if (productsResult case Err(:final failure)) {
      emit(state.copyWith(status: ShopHomeStatus.failure, failure: failure));
      return;
    }

    final categories = (categoriesResult as Ok).value;
    final products = (productsResult as Ok).value;

    emit(
      state.copyWith(
        status: products.isEmpty
            ? ShopHomeStatus.empty
            : ShopHomeStatus.success,
        categories: categories,
        products: products,
      ),
    );
  }
}
