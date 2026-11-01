import 'package:flutter_bloc/flutter_bloc.dart';

import 'stocktake_state.dart';

class StocktakeCubit extends Cubit<StocktakeState> {
  StocktakeCubit({String initialWarehouse = 'Downtown'})
    : super(StocktakeState(warehouse: initialWarehouse));

  void warehouseChanged(String value) => emit(state.copyWith(warehouse: value));

  void barcodeChanged(String value) => emit(state.copyWith(barcode: value));

  void noteChanged(String value) => emit(state.copyWith(note: value));

  void confirm() => emit(state.copyWith(isSubmitted: true));
}
