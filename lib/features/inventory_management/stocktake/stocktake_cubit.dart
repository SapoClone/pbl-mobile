import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_parsing.dart';
import '../../../core/api/api_service.dart';
import 'stocktake_state.dart';

class StocktakeCubit extends Cubit<StocktakeState> {
  StocktakeCubit({
    required ApiService apiService,
    String initialWarehouse = '',
    String? branchId,
  }) : _apiService = apiService,
       _initialWarehouse = initialWarehouse,
       _branchId = branchId,
       super(StocktakeState(warehouse: initialWarehouse));

  final ApiService _apiService;
  final String _initialWarehouse;
  final String? _branchId;

  Future<void> loadWarehouses() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final response = await _apiService.getWarehouses(
        kind: 'BRANCH',
        branchId: _branchId,
      );
      final warehouses = apiItems({'data': response})
          .map(
            (raw) => StocktakeWarehouse(
              id: apiString(raw, ['id']),
              name: apiString(raw, ['name', 'code']),
              branchId: raw['branchId']?.toString(),
            ),
          )
          .where((warehouse) => warehouse.id.isNotEmpty)
          .toList(growable: false);
      final matching = warehouses.where((w) => w.name == _initialWarehouse);
      final selected = matching.isNotEmpty
          ? matching.first
          : (warehouses.isNotEmpty ? warehouses.first : null);
      emit(
        state.copyWith(
          isLoading: false,
          warehouses: warehouses,
          warehouse: selected?.name ?? _initialWarehouse,
          warehouseId: selected?.id ?? '',
        ),
      );
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: apiError(error)));
    }
  }

  void warehouseChanged(String id) {
    final matches = state.warehouses.where((item) => item.id == id);
    if (matches.isEmpty) return;
    final selected = matches.first;
    emit(state.copyWith(warehouse: selected.name, warehouseId: selected.id));
  }

  void barcodeChanged(String value) => emit(state.copyWith(barcode: value));
  void noteChanged(String value) => emit(state.copyWith(note: value));

  Future<bool> startStocktake() async {
    if (state.warehouseId.isEmpty) {
      emit(state.copyWith(errorMessage: 'No active warehouse is available.'));
      return false;
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      final warehouse = state.warehouses.firstWhere(
        (w) => w.id == state.warehouseId,
      );
      final stockResponse = await _apiService.getStockLevels(
        branchId: warehouse.branchId,
        limit: 100,
      );
      final stockRows = [...apiItems(stockResponse)];
      final pagination = apiMap(stockResponse['pagination']);
      final pages = apiNumber(pagination, ['totalPages'], 1).toInt();
      for (var page = 2; page <= pages; page++) {
        stockRows.addAll(
          apiItems(
            await _apiService.getStockLevels(
              branchId: warehouse.branchId,
              page: page,
              limit: 100,
            ),
          ),
        );
      }
      final skuIds = state.barcode.trim().isEmpty
          ? stockRows
                .map((row) => apiString(row, ['variantId', 'skuId', 'id']))
                .where((id) => id.isNotEmpty)
                .toSet()
                .toList(growable: false)
          : await _lookupScannedSku(warehouse.branchId, state.barcode.trim());
      final response = await _apiService.createStocktake(
        body: {
          'warehouseId': state.warehouseId,
          'note': state.note,
          'skuIds': skuIds,
        },
      );
      final document = apiMap(response['data'] ?? response);
      final labels = <String, String>{
        for (final row in stockRows)
          apiString(row, ['variantId', 'skuId', 'id']): apiString(row, [
            'sku',
            'skuCode',
            'name',
          ]),
      };
      final lines = apiItems({'data': document['items']})
          .map((item) {
            final skuId = apiString(item, ['skuId']);
            final expected = apiNumber(item, ['snapshotOnHandQty']).toInt();
            return StocktakeLine(
              skuId: skuId,
              sku: labels[skuId] ?? skuId,
              expected: expected,
              actual: expected,
            );
          })
          .toList(growable: false);
      emit(
        state.copyWith(
          isSubmitting: false,
          documentId: apiString(document, ['id']),
          lines: lines,
          clearError: true,
        ),
      );
      return state.documentId.isNotEmpty;
    } catch (error) {
      emit(state.copyWith(isSubmitting: false, errorMessage: apiError(error)));
      return false;
    }
  }

  Future<List<String>> _lookupScannedSku(String? branchId, String code) async {
    if (branchId == null || branchId.isEmpty) {
      throw const FormatException(
        'The selected warehouse is not linked to a branch.',
      );
    }
    final response = await _apiService.lookupStock(
      branchId: branchId,
      code: code,
    );
    final item = apiMap(response['data'] ?? response);
    final id = apiString(item, ['variantId', 'skuId', 'id']);
    if (id.isEmpty)
      throw const FormatException('No product matched that SKU or barcode.');
    return [id];
  }

  void countChanged(int index, int actual) {
    if (index < 0 || index >= state.lines.length || actual < 0) return;
    final lines = [...state.lines];
    lines[index] = lines[index].copyWith(actual: actual);
    emit(state.copyWith(lines: lines));
  }

  Future<void> confirm() async {
    if (state.documentId.isEmpty || state.lines.isEmpty) {
      emit(
        state.copyWith(errorMessage: 'There are no stock items to confirm.'),
      );
      return;
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      await _apiService.recordStocktakeCounts(
        state.documentId,
        body: {
          'counts': state.lines
              .map(
                (line) => {
                  'skuId': line.skuId,
                  'countedQty': line.actual.toString(),
                },
              )
              .toList(growable: false),
        },
      );
      await _apiService.approveStocktake(
        state.documentId,
        body: {if (state.note.trim().isNotEmpty) 'note': state.note.trim()},
      );
      emit(state.copyWith(isSubmitting: false, isSubmitted: true));
    } catch (error) {
      emit(state.copyWith(isSubmitting: false, errorMessage: apiError(error)));
    }
  }
}
