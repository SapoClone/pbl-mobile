import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../core/di/di.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'inventory_management_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _green = Color(0xFF20B875);
const _fontFamily = AppTheme.fontFamily;

class InventoryDetailPage extends StatelessWidget {
  const InventoryDetailPage({super.key, required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    final reserved = item.quantity > 4 ? 4 : 0;
    final available = item.quantity - reserved;
    final branchStocks = auth.canManageMultipleBranches
        ? <String, int>{
            'Downtown': (item.quantity * 0.32).round(),
            'Westside': (item.quantity * 0.56).round(),
            'Riverside':
                item.quantity -
                (item.quantity * 0.32).round() -
                (item.quantity * 0.56).round(),
          }
        : <String, int>{auth.activeBranch: item.quantity};
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Inventory',
          style: TextStyle(
            fontFamily: _fontFamily,
            color: _textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: _cardDecoration,
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 82,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F3F7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.dry_cleaning_rounded, size: 40),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: _titleStyle),
                      const SizedBox(height: 7),
                      Text('SKU: ${item.sku}', style: _infoStyle),
                      const SizedBox(height: 4),
                      Text('Barcode: 090123456789', style: _infoStyle),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: _cardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  auth.canManageMultipleBranches
                      ? 'Inventory by branch'
                      : 'Branch inventory',
                  style: _titleStyle,
                ),
                const SizedBox(height: 12),
                ...branchStocks.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: _blue,
                        ),
                        const SizedBox(width: 6),
                        Expanded(child: Text(entry.key)),
                        Text('${entry.value}', style: _titleStyle),
                      ],
                    ),
                  ),
                ),
                const Divider(color: _border),
                Row(
                  children: [
                    const Expanded(child: Text('Total', style: _titleStyle)),
                    Text('${item.quantity}', style: _titleStyle),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: _cardDecoration,
            child: Column(
              children: [
                _StockRow(label: 'Physical stock', value: item.quantity),
                const SizedBox(height: 12),
                _StockRow(label: 'Reserved', value: reserved),
                const SizedBox(height: 12),
                _StockRow(label: 'Available', value: available, color: _green),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.label, required this.value, this.color});

  final String label;
  final int value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          '$value',
          style: TextStyle(
            fontFamily: _fontFamily,
            color: color ?? _textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

const _titleStyle = TextStyle(
  fontFamily: _fontFamily,
  color: _textPrimary,
  fontSize: 13,
  fontWeight: FontWeight.w700,
);
const _infoStyle = TextStyle(
  fontFamily: _fontFamily,
  color: _textSecondary,
  fontSize: 11,
);
final _cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
  border: Border.all(color: _border),
);
