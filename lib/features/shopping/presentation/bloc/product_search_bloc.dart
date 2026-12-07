import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/shopping/domain/usecases/search_products.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_search_event.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_search_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductSearchBloc extends Bloc<ProductSearchEvent, ProductSearchState> {
  ProductSearchBloc({required this._searchProducts})
    : super(const ProductSearchState()) {
    on<SearchInitialized>(_onInitialized, transformer: restartable());
    on<SearchQueryChanged>(_onQueryChanged, transformer: restartable());
    on<SearchCategorySelected>(_onCategorySelected, transformer: restartable());
    on<SearchInStockToggled>(_onInStockToggled, transformer: restartable());
    on<SearchOrganicToggled>(_onOrganicToggled, transformer: restartable());
    on<SearchUnderFiveToggled>(_onUnderFiveToggled, transformer: restartable());
  }

  final SearchProducts _searchProducts;

  Future<void> _onInitialized(
    SearchInitialized event,
    Emitter<ProductSearchState> emit,
  ) async {
    await _runSearch(
      emit,
      state.copyWith(
        categoryId: event.categoryId,
        clearCategory: event.categoryId == null,
      ),
    );
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<ProductSearchState> emit,
  ) async {
    await _runSearch(emit, state.copyWith(query: event.query));
  }

  Future<void> _onCategorySelected(
    SearchCategorySelected event,
    Emitter<ProductSearchState> emit,
  ) async {
    await _runSearch(
      emit,
      state.copyWith(
        categoryId: event.categoryId,
        clearCategory: event.categoryId == null,
      ),
    );
  }

  Future<void> _onInStockToggled(
    SearchInStockToggled event,
    Emitter<ProductSearchState> emit,
  ) async {
    await _runSearch(emit, state.copyWith(inStockOnly: !state.inStockOnly));
  }

  Future<void> _onOrganicToggled(
    SearchOrganicToggled event,
    Emitter<ProductSearchState> emit,
  ) async {
    await _runSearch(emit, state.copyWith(organicOnly: !state.organicOnly));
  }

  Future<void> _onUnderFiveToggled(
    SearchUnderFiveToggled event,
    Emitter<ProductSearchState> emit,
  ) async {
    await _runSearch(emit, state.copyWith(underFiveOnly: !state.underFiveOnly));
  }

  Future<void> _runSearch(
    Emitter<ProductSearchState> emit,
    ProductSearchState next,
  ) async {
    emit(
      next.copyWith(status: ProductSearchStatus.loading, clearFailure: true),
    );

    final result = await _searchProducts(
      SearchProductsParams(
        query: next.query,
        categoryId: next.categoryId,
        inStockOnly: next.inStockOnly,
        organicOnly: next.organicOnly,
        maxPriceCents: next.underFiveOnly ? 500 : null,
      ),
    );

    switch (result) {
      case Ok(:final value):
        emit(
          next.copyWith(
            status: value.isEmpty
                ? ProductSearchStatus.empty
                : ProductSearchStatus.success,
            products: value,
          ),
        );
      case Err(:final failure):
        emit(
          next.copyWith(status: ProductSearchStatus.failure, failure: failure),
        );
    }
  }
}
