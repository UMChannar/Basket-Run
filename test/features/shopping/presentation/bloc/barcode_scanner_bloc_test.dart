import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:basket_run/features/shopping/domain/entities/product_variant.dart';
import 'package:basket_run/features/shopping/domain/usecases/find_product_by_barcode.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_bloc.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_event.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFindProductByBarcode extends Mock implements FindProductByBarcode {}

void main() {
  late _MockFindProductByBarcode findByBarcode;

  const milk = Product(
    id: 'prod_milk',
    categoryId: 'cat_dairy',
    name: 'Organic Whole Milk',
    description: 'Farm fresh',
    icon: '🥛',
    barcode: '049000028904',
    rating: 4.8,
    reviewCount: 94,
    stockQty: 3,
    isOrganic: true,
    variants: [
      ProductVariant(
        id: 'var_milk_1l',
        productId: 'prod_milk',
        label: '1 Liter',
        subtitle: 'Carton',
        priceCents: 380,
        isDefault: true,
      ),
    ],
  );

  setUp(() {
    findByBarcode = _MockFindProductByBarcode();
  });

  blocTest<BarcodeScannerBloc, BarcodeScannerState>(
    'emits loading then matched when barcode exists',
    setUp: () {
      when(() => findByBarcode('049000028904'))
          .thenAnswer((_) async => const Ok(milk));
    },
    build: () => BarcodeScannerBloc(findProductByBarcode: findByBarcode),
    act: (bloc) => bloc.add(const BarcodeDetected('049000028904')),
    expect: () => const [
      BarcodeScannerState(
        status: BarcodeScannerStatus.loading,
        lastBarcode: '049000028904',
      ),
      BarcodeScannerState(
        status: BarcodeScannerStatus.matched,
        lastBarcode: '049000028904',
        matchedProduct: milk,
      ),
    ],
  );

  blocTest<BarcodeScannerBloc, BarcodeScannerState>(
    'emits notFound when barcode is unknown',
    setUp: () {
      when(() => findByBarcode('000'))
          .thenAnswer((_) async => const Err(NotFoundFailure('Not found')));
    },
    build: () => BarcodeScannerBloc(findProductByBarcode: findByBarcode),
    act: (bloc) => bloc.add(const BarcodeDetected('000')),
    expect: () => const [
      BarcodeScannerState(
        status: BarcodeScannerStatus.loading,
        lastBarcode: '000',
      ),
      BarcodeScannerState(
        status: BarcodeScannerStatus.notFound,
        lastBarcode: '000',
        failure: NotFoundFailure('Not found'),
      ),
    ],
  );
}
