import 'package:equatable/equatable.dart';

enum CustomerManagementStatus { initial, loading, success, failure }

enum CustomerTier { retail, member, vip }

enum CustomerFilter { all, retail, member, vip }

class CustomerItem extends Equatable {
  const CustomerItem({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.tier,
    required this.totalSpent,
    required this.orderCount,
    required this.points,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final CustomerTier tier;
  final int totalSpent;
  final int orderCount;
  final int points;

  @override
  List<Object> get props => [
    id,
    name,
    phone,
    email,
    tier,
    totalSpent,
    orderCount,
    points,
  ];
}

class CustomerManagementState extends Equatable {
  const CustomerManagementState({
    this.status = CustomerManagementStatus.initial,
    this.customers = const [],
    this.selectedFilter = CustomerFilter.all,
    this.searchQuery = '',
    this.errorMessage,
  });

  final CustomerManagementStatus status;
  final List<CustomerItem> customers;
  final CustomerFilter selectedFilter;
  final String searchQuery;
  final String? errorMessage;

  List<CustomerItem> get visibleCustomers {
    final query = searchQuery.trim().toLowerCase();
    return customers
        .where((customer) {
          final matchesFilter = switch (selectedFilter) {
            CustomerFilter.all => true,
            CustomerFilter.retail => customer.tier == CustomerTier.retail,
            CustomerFilter.member => customer.tier == CustomerTier.member,
            CustomerFilter.vip => customer.tier == CustomerTier.vip,
          };
          final matchesSearch =
              query.isEmpty ||
              customer.name.toLowerCase().contains(query) ||
              customer.phone.toLowerCase().contains(query) ||
              customer.email.toLowerCase().contains(query);
          return matchesFilter && matchesSearch;
        })
        .toList(growable: false);
  }

  CustomerManagementState copyWith({
    CustomerManagementStatus? status,
    List<CustomerItem>? customers,
    CustomerFilter? selectedFilter,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerManagementState(
      status: status ?? this.status,
      customers: customers ?? this.customers,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    customers,
    selectedFilter,
    searchQuery,
    errorMessage,
  ];
}
