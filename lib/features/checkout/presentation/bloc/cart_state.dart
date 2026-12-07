import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_summary.dart';
import 'package:basket_run/features/checkout/domain/services/cart_pricing_calculator.dart';
import 'package:equatable/equatable.dart';

enum CartStatus { initial, loading, success, empty, failure }

final class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.initial,
    this.items = const [],
    this.failure,
  });

  final CartStatus status;
  final List<CartItem> items;
  final Failure? failure;

  CartSummary get summary => CartPricingCalculator.calculate(items: items);

  CartState copyWith({
    CartStatus? status,
    List<CartItem>? items,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return CartState(
      status: status ?? this.status,
      items: items ?? this.items,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, items, failure];
}
