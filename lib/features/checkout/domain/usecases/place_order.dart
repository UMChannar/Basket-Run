import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/checkout/domain/repositories/cart_repository.dart';
import 'package:equatable/equatable.dart';

final class PlaceOrderParams extends Equatable {
  const PlaceOrderParams({
    required this.addressSnapshot,
    required this.slotDate,
    required this.slotWindow,
    required this.paymentMethod,
    required this.deliveryFeeCents,
  });

  final String addressSnapshot;
  final String slotDate;
  final String slotWindow;
  final String paymentMethod;
  final int deliveryFeeCents;

  @override
  List<Object?> get props => [
    addressSnapshot,
    slotDate,
    slotWindow,
    paymentMethod,
    deliveryFeeCents,
  ];
}

class PlaceOrder implements UseCase<String, PlaceOrderParams> {
  const PlaceOrder(this._repository);

  final CartRepository _repository;

  @override
  Future<Result<String>> call(PlaceOrderParams params) =>
      _repository.placeOrder(
        addressSnapshot: params.addressSnapshot,
        slotDate: params.slotDate,
        slotWindow: params.slotWindow,
        paymentMethod: params.paymentMethod,
        deliveryFeeCents: params.deliveryFeeCents,
      );
}
