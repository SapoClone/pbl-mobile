import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/resources/app_theme.dart';
import '../../../core/di/di.dart';
import '../../../navigation/route_const.dart';
import '../../authentication/data/repository/authentication_repository.dart';
import 'stocktake_cubit.dart';
import 'stocktake_state.dart';

const _blue = Color(0xFF0B6EF3);
const _background = Color(0xFFF7F9FC);
const _textPrimary = Color(0xFF17233C);
const _border = Color(0xFFE2E8F0);
const _fontFamily = AppTheme.fontFamily;

class StocktakePage extends StatelessWidget {
  const StocktakePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    return BlocProvider(
      create: (_) => StocktakeCubit(initialWarehouse: auth.activeBranch),
      child: const _StocktakeView(),
    );
  }
}

class _StocktakeView extends StatelessWidget {
  const _StocktakeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StocktakeCubit, StocktakeState>(
      builder: (context, state) {
        final canManageMultipleBranches =
            getIt<AuthenticationRepository>().canManageMultipleBranches;
        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            title: const Text(
              'Kiểm kho',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: _textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                canManageMultipleBranches ? 'Chọn kho' : 'Chi nhánh kiểm kho',
                style: _labelStyle,
              ),
              const SizedBox(height: 8),
              if (canManageMultipleBranches)
                DropdownButtonFormField<String>(
                  initialValue: state.warehouse,
                  decoration: _inputDecoration(),
                  items: const ['Hải Châu', 'Thanh Khê', 'Sơn Trà']
                      .map(
                        (warehouse) => DropdownMenuItem(
                          value: warehouse,
                          child: Text(warehouse),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      context.read<StocktakeCubit>().warehouseChanged(value);
                    }
                  },
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: _blue,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Text(state.warehouse, style: _labelStyle),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              const Text('Quét mã sản phẩm', style: _labelStyle),
              const SizedBox(height: 8),
              Container(
                height: 104,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F5FF),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: const Color(0xFFDCE8FF)),
                ),
                child: const Center(
                  child: Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 45,
                    color: _blue,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Hoặc nhập thủ công', style: _labelStyle),
              const SizedBox(height: 8),
              TextField(
                cursorColor: _blue,
                style: const TextStyle(
                  fontFamily: _fontFamily,
                  color: _textPrimary,
                  fontSize: 14,
                ),
                onChanged: context.read<StocktakeCubit>().barcodeChanged,
                decoration: _inputDecoration(hintText: 'SKU / Barcode'),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _border)),
              ),
              child: SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: () =>
                      context.pushNamed(AppRouteName.stocktakeConfirmation),
                  style: FilledButton.styleFrom(backgroundColor: _blue),
                  child: const Text(
                    'Bắt đầu kiểm kho',
                    style: TextStyle(
                      fontFamily: _fontFamily,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

const _labelStyle = TextStyle(
  fontFamily: _fontFamily,
  color: _textPrimary,
  fontSize: 12,
  fontWeight: FontWeight.w700,
);

InputDecoration _inputDecoration({String? hintText}) {
  return InputDecoration(
    hintText: hintText,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _blue),
    ),
  );
}
