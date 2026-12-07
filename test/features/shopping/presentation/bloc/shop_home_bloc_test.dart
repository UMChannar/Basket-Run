import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/shopping/domain/entities/category.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:basket_run/features/shopping/domain/entities/product_variant.dart';
import 'package:basket_run/features/shopping/domain/usecases/get_categories.dart';
import 'package:basket_run/features/shopping/domain/usecases/get_products.dart';
import 'package:basket_run/features/shopping/presentation/bloc/shop_home_bloc.dart';
import 'package:basket_run/features/shopping/presentation/bloc/shop_home_event.dart';
import 'package:basket_run/features/shopping/presentation/bloc/shop_home_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetCategories extends Mock implements GetCategories {}

class _MockGetProducts extends Mock implements GetProducts {}

void main() {
  late _MockGetCategories getCategories;
  late _MockGetProducts getProducts;

  const sampleCat = Category(
    id: 'cat_fruits',
    name: 'Fruits',
    icon: '🍓',
    sortOrder: 1,
  );
  const sampleProduct = Product(
    id: 'prod_1',
    categoryId: 'cat_fruits',
    name: 'Bananas',
    description: 'Sweet bananas',
    icon: '🍌',
    barcode: '123456',
    rating: 4.8,
    reviewCount: 20,
    stockQty: 10,
    isOrganic: true,
    variants: [
      ProductVariant(
        id: 'var_1',
        productId: 'prod_1',
        label: '500g',
        subtitle: 'Bunch',
        priceCents: 180,
        isDefault: true,
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getCategories = _MockGetCategories();
    getProducts = _MockGetProducts();
  });

  blocTest<ShopHomeBloc, ShopHomeState>(
    'emits loading then success on ShopHomeStarted',
    setUp: () {
      when(() => getCategories(any()))
          .thenAnswer((_) async => const Ok([sampleCat]));
      when(() => getProducts(null))
          .thenAnswer((_) async => const Ok([sampleProduct]));
    },
    build: () =>
        ShopHomeBloc(getCategories: getCategories, getProducts: getProducts),
    act: (bloc) => bloc.add(const ShopHomeStarted()),
    expect: () => const [
      ShopHomeState(status: ShopHomeStatus.loading),
      ShopHomeState(
        status: ShopHomeStatus.success,
        categories: [sampleCat],
        products: [sampleProduct],
      ),
    ],
  );

  blocTest<ShopHomeBloc, ShopHomeState>(
    'emits failure when getProducts returns Err',
    setUp: () {
      when(() => getCategories(any()))
          .thenAnswer((_) async => const Ok([sampleCat]));
      when(() => getProducts(null)).thenAnswer(
        (_) async => const Err(CacheFailure('Failed to load products')),
      );
    },
    build: () =>
        ShopHomeBloc(getCategories: getCategories, getProducts: getProducts),
    act: (bloc) => bloc.add(const ShopHomeStarted()),
    expect: () => const [
      ShopHomeState(status: ShopHomeStatus.loading),
      ShopHomeState(
        status: ShopHomeStatus.failure,
        failure: CacheFailure('Failed to load products'),
      ),
    ],
  );
}
