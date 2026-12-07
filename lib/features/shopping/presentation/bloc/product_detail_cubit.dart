import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/shopping/domain/entities/product_variant.dart';
import 'package:basket_run/features/shopping/domain/services/stock_policy.dart';
import 'package:basket_run/features/shopping/domain/usecases/get_product_by_id.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit({required this._getProductById})
    : super(const ProductDetailState());

  final GetProductById _getProductById;

  Future<void> load(String productId) async {
    emit(
      state.copyWith(status: ProductDetailStatus.loading, clearFailure: true),
    );
    final result = await _getProductById(productId);
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ProductDetailStatus.success,
            product: value,
            selectedVariant: value.defaultVariant,
            quantity: value.stockQty > 0 ? 1 : 0,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(status: ProductDetailStatus.failure, failure: failure),
        );
    }
  }

  void selectVariant(ProductVariant variant) {
    emit(state.copyWith(selectedVariant: variant));
  }

  void incrementQuantity() {
    final product = state.product;
    if (product == null) return;
    final next = StockPolicy.clampQuantity(
      stockQty: product.stockQty,
      requestedQty: state.quantity + 1,
    );
    emit(state.copyWith(quantity: next));
  }

  void decrementQuantity() {
    final product = state.product;
    if (product == null) return;
    final next = StockPolicy.clampQuantity(
      stockQty: product.stockQty,
      requestedQty: state.quantity - 1,
    );
    emit(state.copyWith(quantity: next));
  }

  void selectSubstitutionPref(String pref) {
    emit(state.copyWith(substitutionPref: pref));
  }
}
