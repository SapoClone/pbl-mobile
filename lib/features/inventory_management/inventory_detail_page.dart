import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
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
    final reserved = item.reserved;
    final available = item.availableQuantity;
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
                      Text(
                        'Barcode: ${item.barcode.isEmpty ? '—' : item.barcode}',
                        style: _infoStyle,
                      ),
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
                Text('Stock at branch', style: _titleStyle),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: _blue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(item.warehouse)),
                    Text('${item.quantity}', style: _titleStyle),
                  ],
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
                _StockInfoRow(
                  label: item.receivedDateLabel,
                  value: item.receivedAt == null
                      ? 'Date unavailable'
                      : DateFormat('dd/MM/yyyy').format(item.receivedAt!),
                ),
                if (item.sourceCode != null) ...[
                  const SizedBox(height: 12),
                  _StockInfoRow(label: 'Reference', value: item.sourceCode!),
                ],
                if (item.receivedAt != null || item.sourceCode != null)
                  const SizedBox(height: 12),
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
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: FilledButton.icon(
            onPressed: () => _showStockAdjustment(context, item),
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Adjust stock'),
            style: FilledButton.styleFrom(
              backgroundColor: _blue,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showStockAdjustment(
  BuildContext context,
  InventoryItem item,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _StockAdjustmentDialog(item: item),
  );
  if (result == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Stock adjustment saved. Refresh inventory to see the new quantity.',
        ),
      ),
    );
  }
}

class _StockAdjustmentDialog extends StatefulWidget {
  const _StockAdjustmentDialog({required this.item});
  final InventoryItem item;

  @override
  State<_StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends State<_StockAdjustmentDialog> {
  StockAdjustmentType _type = StockAdjustmentType.stockIn;
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final quantity = int.tryParse(_quantityController.text.trim());
    if (quantity == null ||
        quantity < 0 ||
        (quantity == 0 && _type != StockAdjustmentType.correction)) {
      setState(
        () => _error = _type == StockAdjustmentType.correction
            ? 'Enter a quantity of 0 or greater.'
            : 'Enter a quantity greater than 0.',
      );
      return;
    }
    final warehouseId = widget.item.warehouseId;
    final skuId = widget.item.variantId;
    if (warehouseId == null ||
        warehouseId.isEmpty ||
        skuId == null ||
        skuId.isEmpty) {
      setState(
        () => _error =
            'This stock row is missing its warehouse or SKU reference.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final service = getIt<ApiService>();
    final key = 'mobile-adjust-${DateTime.now().microsecondsSinceEpoch}';
    try {
      switch (_type) {
        case StockAdjustmentType.stockIn:
          await service.createStockReceipt(
            idempotencyKey: key,
            body: {
              'warehouseId': warehouseId,
              'sourceType': 'ADJUSTMENT',
              'note': _noteController.text.trim(),
              'autoPost': true,
              'items': [
                {
                  'skuId': skuId,
                  'qty': quantity.toString(),
                  'unitCost': widget.item.costPrice,
                },
              ],
            },
          );
          break;
        case StockAdjustmentType.stockOut:
          await service.createStockIssue(
            idempotencyKey: key,
            body: {
              'warehouseId': warehouseId,
              'reasonCode': 'MANUAL_WITHDRAWAL',
              'note': _noteController.text.trim(),
              'autoPost': true,
              'items': [
                {'skuId': skuId, 'qty': quantity.toString()},
              ],
            },
          );
          break;
        case StockAdjustmentType.correction:
          final response = await service.createStocktake(
            body: {
              'warehouseId': warehouseId,
              'note': _noteController.text.trim(),
              'skuIds': [skuId],
            },
          );
          final stocktakeId = apiString(apiMap(response['data'] ?? response), [
            'id',
          ]);
          await service.recordStocktakeCounts(
            stocktakeId,
            body: {
              'counts': [
                {'skuId': skuId, 'countedQty': quantity.toString()},
              ],
            },
          );
          await service.approveStocktake(
            stocktakeId,
            body: {
              if (_noteController.text.trim().isNotEmpty)
                'note': _noteController.text.trim(),
            },
          );
          break;
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted)
        setState(() {
          _saving = false;
          _error = apiError(error);
        });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Adjust stock'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButtonFormField<StockAdjustmentType>(
          initialValue: _type,
          items: const [
            DropdownMenuItem(
              value: StockAdjustmentType.stockIn,
              child: Text('Stock in'),
            ),
            DropdownMenuItem(
              value: StockAdjustmentType.stockOut,
              child: Text('Stock out'),
            ),
            DropdownMenuItem(
              value: StockAdjustmentType.correction,
              child: Text('Set physical count'),
            ),
          ],
          onChanged: _saving
              ? null
              : (value) {
                  if (value != null) setState(() => _type = value);
                },
          decoration: const InputDecoration(labelText: 'Adjustment type'),
        ),
        TextField(
          controller: _quantityController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: _type == StockAdjustmentType.correction
                ? 'Actual quantity'
                : 'Quantity',
          ),
        ),
        TextField(
          controller: _noteController,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? 'Saving…' : 'Save'),
      ),
    ],
  );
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

class _StockInfoRow extends StatelessWidget {
  const _StockInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: _textPrimary,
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
