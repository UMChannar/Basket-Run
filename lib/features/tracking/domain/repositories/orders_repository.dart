import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';

abstract interface class OrdersRepository {
  Stream<Result<List<GroceryOrder>>> watchOrders();
  Future<Result<GroceryOrder?>> getLatestActiveOrder();
  Future<Result<void>> advanceOrderStatus(String orderId);
  Future<Result<int>> reorderPastOrder(String orderId);
}
