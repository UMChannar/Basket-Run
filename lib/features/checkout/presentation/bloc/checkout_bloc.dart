import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/checkout/domain/usecases/place_order.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

final class CheckoutPaymentSelected extends CheckoutEvent {
  const CheckoutPaymentSelected(this.paymentMethod);

  final String paymentMethod;

  @override
  List<Object?> get props => [paymentMethod];
}

final class CheckoutOrderSubmitted extends CheckoutEvent {
  const CheckoutOrderSubmitted({
    required this.addressSnapshot,
    required this.slotDate,
    required this.slotWindow,
    required this.deliveryFeeCents,
  });

  final String addressSnapshot;
  final String slotDate;
  final String slotWindow;
  final int deliveryFeeCents;

  @override
  List<Object?> get props => [
    addressSnapshot,
    slotDate,
    slotWindow,
    deliveryFeeCents,
  ];
}

enum CheckoutStatus { idle, submitting, success, failure }

final class CheckoutState extends Equatable {
  const CheckoutState({
    this.status = CheckoutStatus.idle,
    this.paymentMethod = 'Visa •••• 4242',
    this.placedOrderId,
    this.failure,
  });

  final CheckoutStatus status;
  final String paymentMethod;
  final String? placedOrderId;
  final Failure? failure;

  CheckoutState copyWith({
    CheckoutStatus? status,
    String? paymentMethod,
    String? placedOrderId,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      placedOrderId: placedOrderId ?? this.placedOrderId,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, paymentMethod, placedOrderId, failure];
}

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc({required this._placeOrder}) : super(const CheckoutState()) {
    on<CheckoutPaymentSelected>(_onPaymentSelected);
    on<CheckoutOrderSubmitted>(_onSubmitted, transformer: droppable());
  }

  final PlaceOrder _placeOrder;

  void _onPaymentSelected(
    CheckoutPaymentSelected event,
    Emitter<CheckoutState> emit,
  ) {
    emit(state.copyWith(paymentMethod: event.paymentMethod));
  }

  Future<void> _onSubmitted(
    CheckoutOrderSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(state.copyWith(status: CheckoutStatus.submitting, clearFailure: true));

    final result = await _placeOrder(
      PlaceOrderParams(
        addressSnapshot: event.addressSnapshot,
        slotDate: event.slotDate,
        slotWindow: event.slotWindow,
        paymentMethod: state.paymentMethod,
        deliveryFeeCents: event.deliveryFeeCents,
      ),
    );

    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(status: CheckoutStatus.success, placedOrderId: value),
        );
      case Err(:final failure):
        emit(state.copyWith(status: CheckoutStatus.failure, failure: failure));
    }
  }
}
