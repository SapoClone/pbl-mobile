import 'package:flutter/material.dart';
import '../../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/resources/app_theme.dart';
import '../../../core/api/api_service.dart';
import '../../../core/di/di.dart';
import '../../../navigation/route_const.dart';
import '../../authentication/data/repository/authentication_repository.dart';
import 'stocktake_cubit.dart';
import 'stocktake_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _border = Color(0xFFE2E8F0);
const _fontFamily = AppTheme.fontFamily;

class StocktakePage extends StatelessWidget {
  const StocktakePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    final activeBranches = auth.branches.where(
      (branch) => branch.name == auth.activeBranch,
    );
    final activeBranchId = activeBranches.isEmpty
        ? null
        : activeBranches.first.id;
    return BlocProvider(
      create: (_) => StocktakeCubit(
        apiService: getIt<ApiService>(),
        initialWarehouse: auth.activeBranch,
        branchId: auth.canManageMultipleBranches ? null : activeBranchId,
      )..loadWarehouses(),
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
            toolbarHeight: 76,
            backgroundColor: _background,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stocktake',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Verify physical inventory',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: Color(0xFF7C899F),
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.errorMessage != null) ...[
                Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                canManageMultipleBranches
                    ? 'Select warehouse'
                    : 'Stocktake branch',
                style: _labelStyle,
              ),
              const SizedBox(height: 8),
              if (canManageMultipleBranches)
                DropdownButtonFormField<String>(
                  key: ValueKey(state.warehouseId),
                  initialValue: state.warehouseId.isEmpty
                      ? null
                      : state.warehouseId,
                  decoration: _inputDecoration(),
                  items: state.warehouses
                      .map(
                        (warehouse) => DropdownMenuItem(
                          value: warehouse.id,
                          child: Text(warehouse.name),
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
                    borderRadius: BorderRadius.circular(16),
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
              const Text('Scan product code', style: _labelStyle),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () async {
                  final barcode = await context.pushNamed<String>(
                    AppRouteName.productScan,
                  );
                  if (barcode != null && context.mounted) {
                    context.read<StocktakeCubit>().barcodeChanged(barcode);
                  }
                },
                child: Container(
                  height: 170,
                  decoration: BoxDecoration(
                    color: AppColors.brandSubtle,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.brandBorder),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 48,
                          color: _blue,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.barcode.isEmpty
                              ? 'Tap to scan a barcode'
                              : 'Scanned: ${state.barcode}',
                          style: const TextStyle(
                            color: _textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Or enter it manually', style: _labelStyle),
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
                  onPressed: state.isLoading || state.isSubmitting
                      ? null
                      : () async {
                          final cubit = context.read<StocktakeCubit>();
                          if (await cubit.startStocktake() && context.mounted) {
                            await context.pushNamed(
                              AppRouteName.stocktakeConfirmation,
                              extra: cubit,
                            );
                          }
                        },
                  style: FilledButton.styleFrom(backgroundColor: _blue),
                  child: Text(
                    state.isSubmitting ? 'Starting…' : 'Start stocktake',
                    style: const TextStyle(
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
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: _border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: _blue),
    ),
  );
}
