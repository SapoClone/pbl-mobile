import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'inventory_management_cubit.dart';
import 'inventory_management_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _green = Color(0xFF20B875);
const _orange = Color(0xFFFF8A3D);
const _red = Color(0xFFFF5A5F);
const _fontFamily = AppTheme.fontFamily;

class InventoryListPage extends StatelessWidget {
  const InventoryListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    return BlocProvider(
      create: (_) => InventoryManagementCubit(
        initialWarehouse: 'All warehouses',
        branchId: auth.activeBranchId,
        apiService: getIt<ApiService>(),
      )..loadInventory(),
      child: const _InventoryListView(),
    );
  }
}

class _InventoryListView extends StatelessWidget {
  const _InventoryListView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryManagementCubit, InventoryManagementState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            backgroundColor: _background,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inventory list',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  state.selectedWarehouse,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Start stocktake',
                onPressed: () => context.pushNamed(AppRouteName.stocktake),
                icon: const Icon(Icons.fact_check_outlined, color: _blue),
              ),
            ],
          ),
          body:
              state.status == InventoryManagementStatus.loading &&
                  state.items.isEmpty
              ? const Center(child: CircularProgressIndicator(color: _blue))
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    if (state.errorMessage != null) ...[
                      Text(
                        state.errorMessage!,
                        style: const TextStyle(color: _red),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      cursorColor: _blue,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textPrimary,
                        fontSize: 14,
                      ),
                      onChanged: context
                          .read<InventoryManagementCubit>()
                          .searchChanged,
                      decoration: InputDecoration(
                        hintText: 'SKU / Barcode...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: _textSecondary,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 11,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: _border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: _blue),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (state.visibleItems.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text('No inventory records found.'),
                        ),
                      ),
                    ...state.visibleItems.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _InventoryTile(item: item),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _InventoryTile extends StatelessWidget {
  const _InventoryTile({required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final isLow = item.isLowStock;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: const BorderSide(color: _border),
      ),
      child: InkWell(
        onTap: () =>
            context.pushNamed(AppRouteName.inventoryDetail, extra: item),
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 66,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F3F7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.dry_cleaning_rounded,
                  color: Color(0xFF313A49),
                  size: 32,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.receivedAt == null
                          ? 'Received date unavailable'
                          : '${item.receivedDateLabel}: ${DateFormat('dd/MM/yyyy').format(item.receivedAt!)}${item.sourceCode == null ? '' : ' · ${item.sourceCode}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Physical stock: ${item.quantity}',
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Available: ${item.availableQuantity}',
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: (isLow ? _orange : _green).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Available: ${item.availableQuantity}',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: isLow ? _orange : _green,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
