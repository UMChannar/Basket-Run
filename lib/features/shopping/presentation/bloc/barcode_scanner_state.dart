import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/features/shopping/domain/entities/product.dart';
import 'package:equatable/equatable.dart';

enum BarcodeScannerStatus { scanning, loading, matched, notFound }

final class BarcodeScannerState extends Equatable {
  const BarcodeScannerState({
    this.status = BarcodeScannerStatus.scanning,
    this.lastBarcode = '',
    this.matchedProduct,
    this.torchEnabled = false,
    this.failure,
  });

  final BarcodeScannerStatus status;
  final String lastBarcode;
  final Product? matchedProduct;
  final bool torchEnabled;
  final Failure? failure;

  BarcodeScannerState copyWith({
    BarcodeScannerStatus? status,
    String? lastBarcode,
    Product? matchedProduct,
    bool clearProduct = false,
    bool? torchEnabled,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return BarcodeScannerState(
      status: status ?? this.status,
      lastBarcode: lastBarcode ?? this.lastBarcode,
      matchedProduct: clearProduct
          ? null
          : (matchedProduct ?? this.matchedProduct),
      torchEnabled: torchEnabled ?? this.torchEnabled,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    lastBarcode,
    matchedProduct,
    torchEnabled,
    failure,
  ];
}
