import 'package:equatable/equatable.dart';

sealed class BarcodeScannerEvent extends Equatable {
  const BarcodeScannerEvent();

  @override
  List<Object?> get props => [];
}

final class BarcodeDetected extends BarcodeScannerEvent {
  const BarcodeDetected(this.barcode);

  final String barcode;

  @override
  List<Object?> get props => [barcode];
}

final class BarcodeTorchToggled extends BarcodeScannerEvent {
  const BarcodeTorchToggled();
}

final class BarcodeScanReset extends BarcodeScannerEvent {
  const BarcodeScanReset();
}
