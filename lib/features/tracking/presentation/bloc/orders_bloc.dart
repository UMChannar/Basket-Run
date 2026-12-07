import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';
import 'package:basket_run/features/tracking/domain/usecases/orders_usecases.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

final class OrdersStarted extends OrdersEvent {
  const OrdersStarted();
}

final class OrderStatusAdvanceRequested extends OrdersEvent {
  const OrderStatusAdvanceRequested(this.orderId);

  final String orderId;

  @override
  List<Object?> get props => [orderId];
}

final class OrderReorderRequested extends OrdersEvent {
  const OrderReorderRequested(this.orderId);

  final String orderId;

  @override
  List<Object?> get props => [orderId];
}

enum OrdersStatus { initial, loading, success, empty, failure }

final class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.initial,
    this.orders = const [],
    this.reorderedItemCount,
    this.failure,
  });

  final OrdersStatus status;
  final List<GroceryOrder> orders;
  final int? reorderedItemCount;
  final Failure? failure;

  List<GroceryOrder> get activeOrders =>
      orders.where((o) => o.status.isActive).toList();

  List<GroceryOrder> get pastOrders =>
      orders.where((o) => !o.status.isActive).toList();

  OrdersState copyWith({
    OrdersStatus? status,
    List<GroceryOrder>? orders,
    int? reorderedItemCount,
    bool clearReordered = false,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      reorderedItemCount: clearReordered
          ? null
          : (reorderedItemCount ?? this.reorderedItemCount),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, orders, reorderedItemCount, failure];
}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc({
    required this._watchOrders,
    required this._advanceOrderStatus,
    required this._reorderPastOrder,
  }) : super(const OrdersState()) {
    on<OrdersStarted>(_onStarted, transformer: restartable());
    on<OrderStatusAdvanceRequested>(_onAdvance, transformer: droppable());
    on<OrderReorderRequested>(_onReorder, transformer: droppable());
  }

  final WatchOrders _watchOrders;
  final AdvanceOrderStatus _advanceOrderStatus;
  final ReorderPastOrder _reorderPastOrder;

  Future<void> _onStarted(
    OrdersStarted event,
    Emitter<OrdersState> emit,
  ) async {
    emit(state.copyWith(status: OrdersStatus.loading, clearFailure: true));
    await emit.forEach<Result<List<GroceryOrder>>>(
      _watchOrders(const NoParams()),
      onData: (result) => switch (result) {
        Ok(:final value) => state.copyWith(
          status: value.isEmpty ? OrdersStatus.empty : OrdersStatus.success,
          orders: value,
          clearReordered: true,
          clearFailure: true,
        ),
        Err(:final failure) => state.copyWith(
          status: OrdersStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  Future<void> _onAdvance(
    OrderStatusAdvanceRequested event,
    Emitter<OrdersState> emit,
  ) async {
    final result = await _advanceOrderStatus(event.orderId);
    if (result case Err(:final failure)) {
      emit(state.copyWith(status: OrdersStatus.failure, failure: failure));
    }
  }

  Future<void> _onReorder(
    OrderReorderRequested event,
    Emitter<OrdersState> emit,
  ) async {
    final result = await _reorderPastOrder(event.orderId);
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(reorderedItemCount: value));
      case Err(:final failure):
        emit(state.copyWith(status: OrdersStatus.failure, failure: failure));
    }
  }
}
