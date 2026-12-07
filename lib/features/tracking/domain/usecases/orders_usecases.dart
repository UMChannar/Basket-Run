import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';
import 'package:basket_run/features/tracking/domain/repositories/orders_repository.dart';

class WatchOrders implements StreamUseCase<List<GroceryOrder>, NoParams> {
  const WatchOrders(this._repository);

  final OrdersRepository _repository;

  @override
  Stream<Result<List<GroceryOrder>>> call(NoParams params) =>
      _repository.watchOrders();
}

class GetLatestActiveOrder implements UseCase<GroceryOrder?, NoParams> {
  const GetLatestActiveOrder(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Result<GroceryOrder?>> call(NoParams params) =>
      _repository.getLatestActiveOrder();
}

class AdvanceOrderStatus implements UseCase<void, String> {
  const AdvanceOrderStatus(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Result<void>> call(String orderId) =>
      _repository.advanceOrderStatus(orderId);
}

class ReorderPastOrder implements UseCase<int, String> {
  const ReorderPastOrder(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Result<int>> call(String orderId) =>
      _repository.reorderPastOrder(orderId);
}
