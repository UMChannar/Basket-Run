import 'package:basket_run/core/constants/app_constants.dart';

enum StockStatus { inStock, lowStock, outOfStock }

abstract final class StockPolicy {
  static StockStatus statusFor(int stockQty) {
    if (stockQty <= 0) return StockStatus.outOfStock;
    if (stockQty <= AppConstants.lowStockThreshold) {
      return StockStatus.lowStock;
    }
    return StockStatus.inStock;
  }

  static bool canFulfill({required int stockQty, required int requestedQty}) {
    return requestedQty > 0 && stockQty >= requestedQty;
  }

  static int clampQuantity({required int stockQty, required int requestedQty}) {
    if (stockQty <= 0) return 0;
    if (requestedQty < 1) return 1;
    if (requestedQty > stockQty) return stockQty;
    return requestedQty;
  }
}
