import 'package:flutter_bloc/flutter_bloc.dart';

import 'product_management_state.dart';

class ProductManagementCubit extends Cubit<ProductManagementState> {
  ProductManagementCubit() : super(const ProductManagementState());

  Future<void> loadProducts() async {
    emit(
      state.copyWith(status: ProductManagementStatus.loading, clearError: true),
    );

    // TODO: Replace mock data with ProductRepository.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    emit(
      state.copyWith(
        status: ProductManagementStatus.success,
        products: const [
          ProductItem(
            id: 'P001',
            name: 'Basic cotton T-shirt',
            sku: 'TS-BASIC-WH-M',
            category: 'T-shirts',
            price: 189000,
            stock: 42,
            barcode: '090123456789',
            costPrice: 120000,
            colors: ['Đen', 'Trắng', 'Xám'],
            sizes: ['S', 'M', 'L', 'XL'],
            branchStocks: {'Hải Châu': 20, 'Thanh Khê': 15, 'Sơn Trà': 7},
            salesChannels: [
              ProductSalesChannel.shopee,
              ProductSalesChannel.lazada,
              ProductSalesChannel.tiktokShop,
            ],
          ),
          ProductItem(
            id: 'P002',
            name: 'Straight fit jeans',
            sku: 'JN-ST-BL-30',
            category: 'Jeans',
            price: 459000,
            stock: 7,
            barcode: '090123456790',
            costPrice: 280000,
            colors: ['Xanh', 'Đen'],
            sizes: ['28', '30', '32'],
            branchStocks: {'Hải Châu': 3, 'Thanh Khê': 2, 'Sơn Trà': 2},
            salesChannels: [
              ProductSalesChannel.shopee,
              ProductSalesChannel.website,
            ],
          ),
          ProductItem(
            id: 'P003',
            name: 'Floral midi dress',
            sku: 'DR-MIDI-FL-S',
            category: 'Dresses',
            price: 529000,
            stock: 0,
            barcode: '090123456791',
            costPrice: 310000,
            colors: ['Đen'],
            sizes: ['S', 'M', 'L'],
            branchStocks: {'Hải Châu': 0, 'Thanh Khê': 0, 'Sơn Trà': 0},
            salesChannels: [
              ProductSalesChannel.lazada,
              ProductSalesChannel.tiktokShop,
            ],
          ),
          ProductItem(
            id: 'P004',
            name: 'Oxford long-sleeve shirt',
            sku: 'SH-OXF-NV-L',
            category: 'Shirts',
            price: 399000,
            stock: 18,
            salesChannels: [ProductSalesChannel.website],
          ),
          ProductItem(
            id: 'P005',
            name: 'Canvas tote bag',
            sku: 'BG-TOTE-BG',
            category: 'Accessories',
            price: 149000,
            stock: 5,
            isActive: false,
            salesChannels: [ProductSalesChannel.pos],
          ),
        ],
      ),
    );
  }

  void searchChanged(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void filterChanged(ProductFilter filter) {
    emit(state.copyWith(selectedFilter: filter));
  }

  void channelChanged(ProductChannelFilter channel) {
    emit(state.copyWith(selectedChannel: channel));
  }

  void saveProduct(ProductItem product) {
    final products = [...state.products];
    final index = products.indexWhere((item) => item.id == product.id);
    if (index == -1) {
      products.insert(0, product);
    } else {
      products[index] = product;
    }
    emit(state.copyWith(products: products));
  }

  void deleteProduct(String id) {
    emit(
      state.copyWith(
        products: state.products.where((item) => item.id != id).toList(),
      ),
    );
  }
}
