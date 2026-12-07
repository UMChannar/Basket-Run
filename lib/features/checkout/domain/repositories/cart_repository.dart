import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';

abstract interface class CartRepository {
  Stream<Result<List<CartItem>>> watchCart();
  Future<Result<List<CartItem>>> getCartItems();
  Future<Result<void>> addToCart({
    required String productId,
    required String variantId,
    required int quantity,
    String substitutionPref = 'similar_brand',
  });
  Future<Result<void>> updateQuantity({
    required String cartItemId,
    required int quantity,
  });
  Future<Result<void>> updateSubstitutionPref({
    required String cartItemId,
    required String substitutionPref,
  });
  Future<Result<void>> removeItem(String cartItemId);
  Future<Result<void>> clearCart();
  Future<Result<String>> placeOrder({
    required String addressSnapshot,
    required String slotDate,
    required String slotWindow,
    required String paymentMethod,
    required int deliveryFeeCents,
  });
}
