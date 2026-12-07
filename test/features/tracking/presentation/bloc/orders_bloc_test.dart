import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';
import 'package:basket_run/features/tracking/domain/usecases/orders_usecases.dart';
import 'package:basket_run/features/tracking/presentation/bloc/orders_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatchOrders extends Mock implements WatchOrders {}

class _MockAdvanceOrderStatus extends Mock implements AdvanceOrderStatus {}

class _MockReorderPastOrder extends Mock implements ReorderPastOrder {}

void main() {
  late _MockWatchOrders watchOrders;
  late _MockAdvanceOrderStatus advanceStatus;
  late _MockReorderPastOrder reorder;

  final sampleOrder = GroceryOrder(
    id: 'ord_1',
    orderNumber: 'BR-1048',
    status: OrderStatus.packing,
    addressSnapshot: 'Home',
    slotDate: 'Today',
    slotWindow: '4:00 – 6:00 PM',
    paymentMethod: 'Apple Pay',
    subtotalCents: 1800,
    deliveryFeeCents: 0,
    totalCents: 1800,
    items: const [],
    createdAt: DateTime.utc(2026, 12, 7),
    updatedAt: DateTime.utc(2026, 12, 7),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    watchOrders = _MockWatchOrders();
    advanceStatus = _MockAdvanceOrderStatus();
    reorder = _MockReorderPastOrder();
  });

  blocTest<OrdersBloc, OrdersState>(
    'emits loading then success when watchOrders emits orders',
    setUp: () {
      when(() => watchOrders(any()))
          .thenAnswer((_) => Stream.value(Ok([sampleOrder])));
    },
    build: () => OrdersBloc(
      watchOrders: watchOrders,
      advanceOrderStatus: advanceStatus,
      reorderPastOrder: reorder,
    ),
    act: (bloc) => bloc.add(const OrdersStarted()),
    expect: () => [
      const OrdersState(status: OrdersStatus.loading),
      OrdersState(status: OrdersStatus.success, orders: [sampleOrder]),
    ],
  );

  blocTest<OrdersBloc, OrdersState>(
    'emits reorderedItemCount on OrderReorderRequested success',
    setUp: () {
      when(() => reorder('ord_1')).thenAnswer((_) async => const Ok(3));
    },
    build: () => OrdersBloc(
      watchOrders: watchOrders,
      advanceOrderStatus: advanceStatus,
      reorderPastOrder: reorder,
    ),
    act: (bloc) => bloc.add(const OrderReorderRequested('ord_1')),
    expect: () => const [OrdersState(reorderedItemCount: 3)],
  );
}
