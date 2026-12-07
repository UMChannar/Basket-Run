import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/features/shopping/domain/usecases/find_product_by_barcode.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_event.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarcodeScannerBloc
    extends Bloc<BarcodeScannerEvent, BarcodeScannerState> {
  BarcodeScannerBloc({required this._findProductByBarcode})
    : super(const BarcodeScannerState()) {
    on<BarcodeDetected>(_onDetected, transformer: droppable());
    on<BarcodeTorchToggled>(_onTorchToggled);
    on<BarcodeScanReset>(_onReset);
  }

  final FindProductByBarcode _findProductByBarcode;

  Future<void> _onDetected(
    BarcodeDetected event,
    Emitter<BarcodeScannerState> emit,
  ) async {
    emit(
      state.copyWith(
        status: BarcodeScannerStatus.loading,
        lastBarcode: event.barcode,
        clearFailure: true,
      ),
    );

    final result = await _findProductByBarcode(event.barcode);
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: BarcodeScannerStatus.matched,
            matchedProduct: value,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: BarcodeScannerStatus.notFound,
            clearProduct: true,
            failure: failure,
          ),
        );
    }
  }

  void _onTorchToggled(
    BarcodeTorchToggled event,
    Emitter<BarcodeScannerState> emit,
  ) {
    emit(state.copyWith(torchEnabled: !state.torchEnabled));
  }

  void _onReset(BarcodeScanReset event, Emitter<BarcodeScannerState> emit) {
    emit(
      state.copyWith(
        status: BarcodeScannerStatus.scanning,
        lastBarcode: '',
        clearProduct: true,
        clearFailure: true,
      ),
    );
  }
}
