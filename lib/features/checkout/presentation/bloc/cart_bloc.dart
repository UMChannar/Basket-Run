import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';
import 'package:basket_run/features/checkout/domain/usecases/add_to_cart.dart';
import 'package:basket_run/features/checkout/domain/usecases/clear_cart.dart';
import 'package:basket_run/features/checkout/domain/usecases/remove_cart_item.dart';
import 'package:basket_run/features/checkout/domain/usecases/update_cart_item_qty.dart';
import 'package:basket_run/features/checkout/domain/usecases/update_cart_substitution.dart';
import 'package:basket_run/features/checkout/domain/usecases/watch_cart.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_event.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({
    required this._watchCart,
    required this._addToCart,
    required this._updateCartItemQty,
    required this._updateCartSubstitution,
    required this._removeCartItem,
    required this._clearCart,
  }) : super(const CartState()) {
    on<CartSubscriptionRequested>(_onSubscribe, transformer: restartable());
    on<CartItemAdded>(_onItemAdded, transformer: sequential());
    on<CartItemQuantityChanged>(_onQtyChanged, transformer: sequential());
    on<CartItemSubstitutionChanged>(_onSubChanged, transformer: sequential());
    on<CartItemRemoved>(_onRemoved, transformer: droppable());
    on<CartCleared>(_onCleared, transformer: droppable());
  }

  final WatchCart _watchCart;
  final AddToCart _addToCart;
  final UpdateCartItemQty _updateCartItemQty;
  final UpdateCartSubstitution _updateCartSubstitution;
  final RemoveCartItem _removeCartItem;
  final ClearCart _clearCart;

  Future<void> _onSubscribe(
    CartSubscriptionRequested event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(status: CartStatus.loading, clearFailure: true));
    await emit.forEach<Result<List<CartItem>>>(
      _watchCart(const NoParams()),
      onData: (result) => switch (result) {
        Ok(:final value) => state.copyWith(
          status: value.isEmpty ? CartStatus.empty : CartStatus.success,
          items: value,
          clearFailure: true,
        ),
        Err(:final failure) => state.copyWith(
          status: CartStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  Future<void> _onItemAdded(
    CartItemAdded event,
    Emitter<CartState> emit,
  ) async {
    final result = await _addToCart(
      AddToCartParams(
        productId: event.productId,
        variantId: event.variantId,
        quantity: event.quantity,
        substitutionPref: event.substitutionPref,
      ),
    );
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: CartStatus.failure, failure: failure));
    }
  }

  Future<void> _onQtyChanged(
    CartItemQuantityChanged event,
    Emitter<CartState> emit,
  ) async {
    final result = await _updateCartItemQty(
      UpdateCartItemQtyParams(
        cartItemId: event.cartItemId,
        quantity: event.quantity,
      ),
    );
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: CartStatus.failure, failure: failure));
    }
  }

  Future<void> _onSubChanged(
    CartItemSubstitutionChanged event,
    Emitter<CartState> emit,
  ) async {
    final result = await _updateCartSubstitution(
      UpdateCartSubParams(
        cartItemId: event.cartItemId,
        substitutionPref: event.substitutionPref,
      ),
    );
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: CartStatus.failure, failure: failure));
    }
  }

  Future<void> _onRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    final result = await _removeCartItem(event.cartItemId);
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: CartStatus.failure, failure: failure));
    }
  }

  Future<void> _onCleared(CartCleared event, Emitter<CartState> emit) async {
    final result = await _clearCart(const NoParams());
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: CartStatus.failure, failure: failure));
    }
  }
}
