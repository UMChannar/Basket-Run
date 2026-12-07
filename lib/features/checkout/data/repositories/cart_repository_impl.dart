import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/guard.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/checkout/data/datasources/cart_local_data_source.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';

final class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(this._local);

  final CartLocalDataSource _local;

  @override
  Stream<Result<List<CartItem>>> watchCart() {
    return _local
        .watchCart()
        .map<Result<List<CartItem>>>(
          (models) => Ok(models.map((m) => m.toEntity()).toList()),
        )
        .handleError(
          (_) => const Err<List<CartItem>>(
            CacheFailure('Unable to load your local basket.'),
          ),
        );
  }

  @override
  Future<Result<List<CartItem>>> getCartItems() => guard(() async {
    final models = await _local.getCartItems();
    return models.map((m) => m.toEntity()).toList();
  });

  @override
  Future<Result<void>> addToCart({
    required String productId,
    required String variantId,
    required int quantity,
    String substitutionPref = 'similar_brand',
  }) => guard(
    () => _local.addToCart(
      productId: productId,
      variantId: variantId,
      quantity: quantity,
      substitutionPref: substitutionPref,
    ),
  );

  @override
  Future<Result<void>> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) => guard(
    () => _local.updateQuantity(cartItemId: cartItemId, quantity: quantity),
  );

  @override
  Future<Result<void>> updateSubstitutionPref({
    required String cartItemId,
    required String substitutionPref,
  }) => guard(
    () => _local.updateSubstitutionPref(
      cartItemId: cartItemId,
      substitutionPref: substitutionPref,
    ),
  );

  @override
  Future<Result<void>> removeItem(String cartItemId) =>
      guard(() => _local.removeItem(cartItemId));

  @override
  Future<Result<void>> clearCart() => guard(_local.clearCart);

  @override
  Future<Result<String>> placeOrder({
    required String addressSnapshot,
    required String slotDate,
    required String slotWindow,
    required String paymentMethod,
    required int deliveryFeeCents,
  }) => guard(
    () => _local.placeOrder(
      addressSnapshot: addressSnapshot,
      slotDate: slotDate,
      slotWindow: slotWindow,
      paymentMethod: paymentMethod,
      deliveryFeeCents: deliveryFeeCents,
    ),
  );
}
