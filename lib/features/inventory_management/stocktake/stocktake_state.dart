import 'package:equatable/equatable.dart';

class StocktakeLine extends Equatable {
  const StocktakeLine({
    required this.sku,
    required this.expected,
    required this.actual,
  });

  final String sku;
  final int expected;
  final int actual;

  int get difference => actual - expected;

  @override
  List<Object> get props => [sku, expected, actual];
}

class StocktakeState extends Equatable {
  const StocktakeState({
    this.warehouse = 'Hải Châu',
    this.barcode = '',
    this.note = '',
    this.lines = const [
      StocktakeLine(sku: 'POLO-M', expected: 18, actual: 17),
      StocktakeLine(sku: 'JEAN-01', expected: 30, actual: 32),
      StocktakeLine(sku: 'VAY-01', expected: 12, actual: 12),
    ],
    this.isSubmitted = false,
  });

  final String warehouse;
  final String barcode;
  final String note;
  final List<StocktakeLine> lines;
  final bool isSubmitted;

  int get discrepancyCount =>
      lines.where((line) => line.difference != 0).length;

  StocktakeState copyWith({
    String? warehouse,
    String? barcode,
    String? note,
    List<StocktakeLine>? lines,
    bool? isSubmitted,
  }) {
    return StocktakeState(
      warehouse: warehouse ?? this.warehouse,
      barcode: barcode ?? this.barcode,
      note: note ?? this.note,
      lines: lines ?? this.lines,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }

  @override
  List<Object> get props => [warehouse, barcode, note, lines, isSubmitted];
}
