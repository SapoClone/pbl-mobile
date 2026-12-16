import 'package:flutter/material.dart';
import '../../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../common/resources/app_theme.dart';
import '../../../core/api/api_service.dart';
import '../../../core/di/di.dart';
import '../../../navigation/route_const.dart';
import '../../authentication/data/repository/authentication_repository.dart';
import '../product_management_state.dart';
import 'product_detail_cubit.dart';
import 'product_detail_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _fontFamily = AppTheme.fontFamily;

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});

  final ProductItem product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProductDetailCubit(product, apiService: getIt<ApiService>())..load(),
      child: const _ProductDetailView(),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        final product = state.product;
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
              'Product details',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: _textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit product',
                onPressed: () async {
                  final saved = await context.pushNamed<bool>(
                    AppRouteName.productEditor,
                    extra: product,
                  );
                  if (saved == true && context.mounted) context.pop(true);
                },
                icon: const Icon(Icons.edit_outlined, color: _blue),
              ),
              IconButton(
                onPressed: () => context.pushNamed(AppRouteName.productScan),
                icon: const Icon(Icons.qr_code_scanner_rounded, color: _blue),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              _ProductIdentity(
                product: product,
                variation: state.selectedVariation,
              ),
              const SizedBox(height: 12),
              _PriceCard(product: product, variation: state.selectedVariation),
              if (state.variations.isNotEmpty) ...[
                const SizedBox(height: 16),
                _VariationsSection(
                  variations: state.variations,
                  attributeOptions: state.attributeOptions,
                  selectedVariationId: state.selectedVariation?.id,
                  onSelected: context
                      .read<ProductDetailCubit>()
                      .variationChanged,
                ),
              ],
              if (state.status == ProductDetailStatus.loading) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(color: _blue),
              ],
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
              if (product.colors.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Colors:', style: _boldLabel),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: product.colors
                      .map(
                        (color) => ChoiceChip(
                          label: Text(color),
                          selected: state.selectedColor == color,
                          showCheckmark: false,
                          selectedColor: _blue,
                          labelStyle: TextStyle(
                            color: state.selectedColor == color
                                ? Colors.white
                                : _textSecondary,
                          ),
                          onSelected: (_) => context
                              .read<ProductDetailCubit>()
                              .colorChanged(color),
                        ),
                      )
                      .toList(),
                ),
              ],
              if (product.sizes.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Sizes:', style: _boldLabel),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: product.sizes
                      .map(
                        (size) => ChoiceChip(
                          label: Text(size),
                          selected: state.selectedSize == size,
                          showCheckmark: false,
                          selectedColor: _blue,
                          labelStyle: TextStyle(
                            color: state.selectedSize == size
                                ? Colors.white
                                : _textSecondary,
                          ),
                          onSelected: (_) => context
                              .read<ProductDetailCubit>()
                              .sizeChanged(size),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 18),
              _StockCard(product: product),
            ],
          ),
        );
      },
    );
  }
}

class _ProductIdentity extends StatelessWidget {
  const _ProductIdentity({required this.product, this.variation});

  final ProductItem product;
  final ProductVariation? variation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 100,
            height: 122,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F3F7),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.dry_cleaning_rounded,
              size: 58,
              color: Color(0xFF252C36),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'SKU:  ${variation?.sku ?? product.sku}',
                  style: _infoStyle,
                ),
                const SizedBox(height: 6),
                Text(
                  'Barcode:  ${product.barcode.isEmpty ? '—' : product.barcode}',
                  style: _infoStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.product, this.variation});

  final ProductItem product;
  final ProductVariation? variation;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.decimalPattern('en');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration,
      child: Row(
        children: [
          Expanded(
            child: Text(
              'VND ${format.format(variation?.price ?? product.price)}',
              style: const TextStyle(
                fontFamily: _fontFamily,
                color: _textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            'Cost: VND ${format.format(product.costPrice)}',
            style: _infoStyle,
          ),
        ],
      ),
    );
  }
}

class _VariationsSection extends StatelessWidget {
  const _VariationsSection({
    required this.variations,
    required this.attributeOptions,
    required this.selectedVariationId,
    required this.onSelected,
  });

  final List<ProductVariation> variations;
  final List<ProductAttributeOption> attributeOptions;
  final String? selectedVariationId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final axisNames = attributeOptions
        .map((attribute) => attribute.name)
        .join(' · ');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Variations', style: _boldLabel),
          if (axisNames.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(axisNames, style: _infoStyle),
          ],
          const SizedBox(height: 10),
          ...variations.map((variation) {
            final selected = variation.id == selectedVariationId;
            final details = variation.attributes.entries
                .map((entry) => '${entry.key}: ${entry.value}')
                .join('  ·  ');
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Material(
                color: selected ? const Color(0xFFEAF1FF) : Colors.white,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () => onSelected(variation.id),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: selected ? _blue : _border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                details.isEmpty ? variation.sku : details,
                                style: const TextStyle(
                                  fontFamily: _fontFamily,
                                  color: _textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (details.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(variation.sku, style: _infoStyle),
                              ],
                            ],
                          ),
                        ),
                        Text(
                          NumberFormat.decimalPattern(
                            'en',
                          ).format(variation.price),
                          style: const TextStyle(
                            color: _textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard({required this.product});

  final ProductItem product;

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    final stocks = product.branchStocks.isEmpty
        ? <String, int>{
            auth.canManageMultipleBranches ? 'Available' : auth.activeBranch:
                product.stock,
          }
        : auth.canManageMultipleBranches
        ? product.branchStocks
        : <String, int>{
            auth.activeBranch: product.branchStocks[auth.activeBranch] ?? 0,
          };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration,
      child: Column(
        children: [
          Row(
            children: [
              const Text('Inventory', style: _boldLabel),
              const Spacer(),
              Text(
                '${stocks.values.fold(0, (sum, value) => sum + value)}',
                style: _boldLabel,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: _border),
          ...stocks.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: _blue,
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: Text(entry.key)),
                  Text('${entry.value}', style: _boldLabel),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _boldLabel = TextStyle(
  fontFamily: _fontFamily,
  color: _textPrimary,
  fontSize: 12,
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
