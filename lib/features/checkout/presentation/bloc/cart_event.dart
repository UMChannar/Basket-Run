import 'package:equatable/equatable.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

final class CartSubscriptionRequested extends CartEvent {
  const CartSubscriptionRequested();
}

final class CartItemAdded extends CartEvent {
  const CartItemAdded({
    required this.productId,
    required this.variantId,
    this.quantity = 1,
    this.substitutionPref = 'similar_brand',
  });

  final String productId;
  final String variantId;
  final int quantity;
  final String substitutionPref;

  @override
  List<Object?> get props => [productId, variantId, quantity, substitutionPref];
}

final class CartItemQuantityChanged extends CartEvent {
  const CartItemQuantityChanged({
    required this.cartItemId,
    required this.quantity,
  });

  final String cartItemId;
  final int quantity;

  @override
  List<Object?> get props => [cartItemId, quantity];
}

final class CartItemSubstitutionChanged extends CartEvent {
  const CartItemSubstitutionChanged({
    required this.cartItemId,
    required this.substitutionPref,
  });

  final String cartItemId;
  final String substitutionPref;

  @override
  List<Object?> get props => [cartItemId, substitutionPref];
}

final class CartItemRemoved extends CartEvent {
  const CartItemRemoved(this.cartItemId);

  final String cartItemId;

  @override
  List<Object?> get props => [cartItemId];
}

final class CartCleared extends CartEvent {
  const CartCleared();
}
