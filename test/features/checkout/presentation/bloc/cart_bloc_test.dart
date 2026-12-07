import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';
import 'package:basket_run/features/checkout/domain/usecases/add_to_cart.dart';
import 'package:basket_run/features/checkout/domain/usecases/clear_cart.dart';
import 'package:basket_run/features/checkout/domain/usecases/remove_cart_item.dart';
import 'package:basket_run/features/checkout/domain/usecases/update_cart_item_qty.dart';
import 'package:basket_run/features/checkout/domain/usecases/update_cart_substitution.dart';
import 'package:basket_run/features/checkout/domain/usecases/watch_cart.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_bloc.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_event.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatchCart extends Mock implements WatchCart {}

class _MockAddToCart extends Mock implements AddToCart {}

class _MockUpdateQty extends Mock implements UpdateCartItemQty {}

class _MockUpdateSub extends Mock implements UpdateCartSubstitution {}

class _MockRemoveItem extends Mock implements RemoveCartItem {}

class _MockClearCart extends Mock implements ClearCart {}

void main() {
  late _MockWatchCart watchCart;
  late _MockAddToCart addToCart;
  late _MockUpdateQty updateQty;
  late _MockUpdateSub updateSub;
  late _MockRemoveItem removeItem;
  late _MockClearCart clearCart;

  const sampleItem = CartItem(
    id: 'c1',
    productId: 'prod_avocado',
    variantId: 'var_avo_500',
    productName: 'Hass Avocados',
    variantLabel: '500g',
    icon: '🥑',
    unitPriceCents: 450,
    quantity: 2,
    stockQty: 10,
    substitutionPref: 'similar_brand',
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    watchCart = _MockWatchCart();
    addToCart = _MockAddToCart();
    updateQty = _MockUpdateQty();
    updateSub = _MockUpdateSub();
    removeItem = _MockRemoveItem();
    clearCart = _MockClearCart();
  });

  blocTest<CartBloc, CartState>(
    'emits loading then success when watchCart emits items',
    setUp: () {
      when(() => watchCart(any()))
          .thenAnswer((_) => Stream.value(const Ok([sampleItem])));
    },
    build: () => CartBloc(
      watchCart: watchCart,
      addToCart: addToCart,
      updateCartItemQty: updateQty,
      updateCartSubstitution: updateSub,
      removeCartItem: removeItem,
      clearCart: clearCart,
    ),
    act: (bloc) => bloc.add(const CartSubscriptionRequested()),
    expect: () => const [
      CartState(status: CartStatus.loading),
      CartState(status: CartStatus.success, items: [sampleItem]),
    ],
  );

  blocTest<CartBloc, CartState>(
    'emits loading then empty when watchCart emits empty list',
    setUp: () {
      when(() => watchCart(any()))
          .thenAnswer((_) => Stream.value(const Ok([])));
    },
    build: () => CartBloc(
      watchCart: watchCart,
      addToCart: addToCart,
      updateCartItemQty: updateQty,
      updateCartSubstitution: updateSub,
      removeCartItem: removeItem,
      clearCart: clearCart,
    ),
    act: (bloc) => bloc.add(const CartSubscriptionRequested()),
    expect: () => const [
      CartState(status: CartStatus.loading),
      CartState(status: CartStatus.empty, items: []),
    ],
  );
}
