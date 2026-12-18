import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/features/inventory_alert/inventory_alert_cubit.dart';
import 'package:flutter_template/features/inventory_alert/inventory_alert_state.dart';

void main() {
  test('loads low-stock alerts with threshold information', () async {
    final cubit = InventoryAlertCubit();
    addTearDown(cubit.close);

    await cubit.loadAlerts();

    expect(cubit.state.status, InventoryAlertStatus.success);
    expect(cubit.state.alerts, hasLength(4));
    expect(
      cubit.state.alerts.every((item) => item.currentStock <= item.threshold),
      isTrue,
    );
  });
}
