import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../common/resources/app_theme.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'product_management_cubit.dart';
import 'product_management_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _green = Color(0xFF20B875);
const _orange = Color(0xFFFF8A3D);
const _red = Color(0xFFFF5A5F);
const _fontFamily = AppTheme.fontFamily;

class ProductManagementPage extends StatelessWidget {
  const ProductManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    return BlocProvider(
      create: (_) => ProductManagementCubit(
        branchId: auth.activeBranchId,
        branchName: auth.activeBranchName,
        apiService: getIt<ApiService>(),
      )..loadProducts(),
      child: const _ProductManagementView(),
    );
  }
}

class _ProductManagementView extends StatelessWidget {
  const _ProductManagementView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductManagementCubit, ProductManagementState>(
      builder: (context, state) {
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
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Products',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  '${state.products.map((product) => product.productId ?? product.id).toSet().length} products',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Add product',
                onPressed: () async {
                  final saved = await context.pushNamed<bool>(
                    AppRouteName.productEditor,
                  );
                  if (saved == true && context.mounted) {
                    await context.read<ProductManagementCubit>().loadProducts();
                  }
                },
                icon: const Icon(Icons.add_circle_outline, color: _blue),
              ),
              IconButton(
                tooltip: 'Scan product code',
                onPressed: () async {
                  final barcode = await context.pushNamed<String>(
                    AppRouteName.productScan,
                  );
                  if (barcode != null && context.mounted) {
                    context.read<ProductManagementCubit>().searchChanged(
                      barcode,
                    );
                  }
                },
                icon: const Icon(Icons.qr_code_scanner_rounded, color: _blue),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body:
              state.status == ProductManagementStatus.loading &&
                  state.products.isEmpty
              ? const Center(child: CircularProgressIndicator(color: _blue))
              : RefreshIndicator(
                  color: _blue,
                  onRefresh: context
                      .read<ProductManagementCubit>()
                      .loadProducts,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                    children: [
                      TextField(
                        cursorColor: _blue,
                        style: const TextStyle(
                          fontFamily: _fontFamily,
                          color: _textPrimary,
                          fontSize: 14,
                        ),
                        onChanged: context
                            .read<ProductManagementCubit>()
                            .searchChanged,
                        decoration: InputDecoration(
                          hintText: 'Search by name, SKU, or barcode...',
                          hintStyle: const TextStyle(fontSize: 12),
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
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: _border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: _blue),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ChannelFilterBar(
                        selectedChannel: state.selectedChannel,
                        onChanged: context
                            .read<ProductManagementCubit>()
                            .channelChanged,
                      ),
                      const SizedBox(height: 12),
                      if (state.visibleProducts.isEmpty)
                        const _EmptyProducts()
                      else
                        ...state.visibleProducts.expand((product) {
                          if (product.inventoryLots.isEmpty) {
                            return [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: _ProductTile(product: product),
                              ),
                            ];
                          }
                          return List.generate(
                            product.inventoryLots.length,
                            (index) => Padding(
                              padding: const EdgeInsets.only(bottom: 9),
                              child: _ProductTile(
                                product: product,
                                lotIndex: index,
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, this.lotIndex});

  final ProductItem product;
  final int? lotIndex;

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthenticationRepository>();
    final lot = lotIndex == null ? null : product.inventoryLots[lotIndex!];
    final stock =
        lot?.available ??
        (auth.canManageMultipleBranches
            ? product.stock
            : product.branchStocks[auth.activeBranch] ?? 0);
    final stockColor = stock == 0
        ? _red
        : stock <= 10
        ? _orange
        : _green;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final changed = await context.pushNamed<bool>(
            AppRouteName.productDetail,
            extra: product,
          );
          if (changed == true && context.mounted) {
            await context.read<ProductManagementCubit>().loadProducts();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _ProductThumbnail(category: product.category),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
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
                      product.variantLabel.isEmpty
                          ? product.sku
                          : '${product.variantLabel} · ${product.sku}',
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: product.salesChannels
                          .map(
                            (channel) => _ChannelBadge(
                              label: _salesChannelLabel(channel),
                            ),
                          )
                          .toList(growable: false),
                    ),
                    const SizedBox(height: 5),
                    if (lot == null)
                      Text(
                        product.lotHistoryLoaded
                            ? 'No receipt record for this stock'
                            : 'Lot history unavailable',
                        style: const TextStyle(
                          fontFamily: _fontFamily,
                          color: _textSecondary,
                          fontSize: 9,
                        ),
                      )
                    else
                      ...product.inventoryLots
                          .where(
                            (batch) =>
                                lotIndex == null ||
                                batch.id == product.inventoryLots[lotIndex!].id,
                          )
                          .map((lot) {
                            final received = lot.receivedAt == null
                                ? lot.sourceType == 'opening'
                                      ? 'Opening stock • no receipt date'
                                      : 'Receipt date not recorded'
                                : DateFormat(
                                    'dd/MM/yyyy',
                                  ).format(lot.receivedAt!);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Text(
                                '$received • ${lot.branchName} • ${lot.available} available',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: _fontFamily,
                                  color: _textSecondary,
                                  fontSize: 9,
                                ),
                              ),
                            );
                          }),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Text(
                          'Stock: $stock',
                          style: TextStyle(
                            fontFamily: _fontFamily,
                            color: stockColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'VND ${NumberFormat.decimalPattern('en').format(product.price)}',
                          style: const TextStyle(
                            fontFamily: _fontFamily,
                            color: _textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: _textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelFilterBar extends StatelessWidget {
  const _ChannelFilterBar({
    required this.selectedChannel,
    required this.onChanged,
  });

  final ProductChannelFilter selectedChannel;
  final ValueChanged<ProductChannelFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ProductChannelFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final channel = ProductChannelFilter.values[index];
          final selected = channel == selectedChannel;
          return ChoiceChip(
            selected: selected,
            showCheckmark: false,
            avatar: Icon(
              _channelIcon(channel),
              size: 16,
              color: selected ? Colors.white : _textSecondary,
            ),
            label: Text(_channelFilterLabel(channel)),
            labelStyle: TextStyle(
              fontFamily: _fontFamily,
              color: selected ? Colors.white : _textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            selectedColor: _blue,
            backgroundColor: Colors.white,
            side: BorderSide(color: selected ? _blue : _border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onSelected: (_) => onChanged(channel),
          );
        },
      ),
    );
  }
}

class _ChannelBadge extends StatelessWidget {
  const _ChannelBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _blue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: _fontFamily,
          color: _blue,
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final icon = category == 'Accessories'
        ? Icons.shopping_bag_outlined
        : Icons.dry_cleaning_rounded;
    return Container(
      width: 58,
      height: 66,
      decoration: BoxDecoration(
        color: _productColor(category),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: const Color(0xFF313A49), size: 32),
    );
  }
}

Color _productColor(String category) {
  return switch (category) {
    'Accessories' => const Color(0xFFFFEEC1),
    'Women' => const Color(0xFFFCE2EC),
    'Men' => const Color(0xFFDFF3FF),
    _ => const Color(0xFFDDF8E9),
  };
}

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, color: _textSecondary, size: 42),
          SizedBox(height: 10),
          Text(
            'No products found',
            style: TextStyle(
              fontFamily: _fontFamily,
              color: _textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

String _channelFilterLabel(ProductChannelFilter channel) {
  return switch (channel) {
    ProductChannelFilter.all => 'All',
    ProductChannelFilter.pos => 'POS',
    ProductChannelFilter.shopee => 'Shopee',
    ProductChannelFilter.lazada => 'Lazada',
    ProductChannelFilter.website => 'Website',
    ProductChannelFilter.tiktokShop => 'TikTok Shop',
  };
}

String _salesChannelLabel(ProductSalesChannel channel) {
  return switch (channel) {
    ProductSalesChannel.pos => 'POS',
    ProductSalesChannel.shopee => 'Shopee',
    ProductSalesChannel.lazada => 'Lazada',
    ProductSalesChannel.website => 'Website',
    ProductSalesChannel.tiktokShop => 'TikTok Shop',
  };
}

IconData _channelIcon(ProductChannelFilter channel) {
  return switch (channel) {
    ProductChannelFilter.all => Icons.apps_rounded,
    ProductChannelFilter.pos => Icons.point_of_sale_rounded,
    ProductChannelFilter.shopee => Icons.shopping_bag_rounded,
    ProductChannelFilter.lazada => Icons.local_mall_rounded,
    ProductChannelFilter.website => Icons.language_rounded,
    ProductChannelFilter.tiktokShop => Icons.music_note_rounded,
  };
}
