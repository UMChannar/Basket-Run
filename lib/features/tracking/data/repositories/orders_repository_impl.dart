import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/guard.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/tracking/data/datasources/orders_local_data_source.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';
import 'package:basket_run/features/tracking/domain/repositories/orders_repository.dart';

final class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._local);

  final OrdersLocalDataSource _local;

  @override
  Stream<Result<List<GroceryOrder>>> watchOrders() {
    return _local
        .watchOrders()
        .map<Result<List<GroceryOrder>>>(
          (models) => Ok(models.map((m) => m.toEntity()).toList()),
        )
        .handleError(
          (_) => const Err<List<GroceryOrder>>(
            CacheFailure('Unable to load orders.'),
          ),
        );
  }

  @override
  Future<Result<GroceryOrder?>> getLatestActiveOrder() => guard(() async {
    final model = await _local.getLatestActiveOrder();
    return model?.toEntity();
  });

  @override
  Future<Result<void>> advanceOrderStatus(String orderId) =>
      guard(() => _local.advanceOrderStatus(orderId));

  @override
  Future<Result<int>> reorderPastOrder(String orderId) =>
      guard(() => _local.reorderPastOrder(orderId));
}
