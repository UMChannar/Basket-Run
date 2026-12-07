import 'package:equatable/equatable.dart';

sealed class ProductSearchEvent extends Equatable {
  const ProductSearchEvent();

  @override
  List<Object?> get props => [];
}

final class SearchInitialized extends ProductSearchEvent {
  const SearchInitialized({this.categoryId});

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class SearchQueryChanged extends ProductSearchEvent {
  const SearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class SearchCategorySelected extends ProductSearchEvent {
  const SearchCategorySelected(this.categoryId);

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class SearchInStockToggled extends ProductSearchEvent {
  const SearchInStockToggled();
}

final class SearchOrganicToggled extends ProductSearchEvent {
  const SearchOrganicToggled();
}

final class SearchUnderFiveToggled extends ProductSearchEvent {
  const SearchUnderFiveToggled();
}
