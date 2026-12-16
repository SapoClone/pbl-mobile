import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
import '../../navigation/route_const.dart';
import 'customer_management_cubit.dart';
import 'customer_management_state.dart';

const _blue = AppColors.brand;
const _blueLight = AppColors.brandLight;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _green = Color(0xFF20B875);
const _red = Color(0xFFFF5A5F);
const _fontFamily = AppTheme.fontFamily;

class CustomerManagementPage extends StatelessWidget {
  const CustomerManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          CustomerManagementCubit(apiService: getIt<ApiService>())
            ..loadCustomers(),
      child: const _CustomerManagementView(),
    );
  }
}

class _CustomerManagementView extends StatelessWidget {
  const _CustomerManagementView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerManagementCubit, CustomerManagementState>(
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
                  'Customers',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  '${state.customers.length} customers',
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          body:
              state.status == CustomerManagementStatus.loading &&
                  state.customers.isEmpty
              ? const Center(child: CircularProgressIndicator(color: _blue))
              : RefreshIndicator(
                  color: _blue,
                  onRefresh: context
                      .read<CustomerManagementCubit>()
                      .loadCustomers,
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
                            .read<CustomerManagementCubit>()
                            .searchChanged,
                        decoration: InputDecoration(
                          hintText: 'Search by name or phone...',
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
                      _CustomerFilters(selected: state.selectedFilter),
                      const SizedBox(height: 12),
                      if (state.errorMessage != null) ...[
                        Text(
                          state.errorMessage!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (state.visibleCustomers.isEmpty)
                        const _EmptyCustomers()
                      else
                        ...state.visibleCustomers.map(
                          (customer) => Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: _CustomerTile(customer: customer),
                          ),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _CustomerFilters extends StatelessWidget {
  const _CustomerFilters({required this.selected});

  final CustomerFilter selected;

  @override
  Widget build(BuildContext context) {
    const filters = [
      (CustomerFilter.all, 'All'),
      (CustomerFilter.retail, 'Retail'),
      (CustomerFilter.member, 'Member'),
      (CustomerFilter.vip, 'VIP'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final active = selected == filter.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter.$2),
              selected: active,
              showCheckmark: false,
              selectedColor: _blue,
              backgroundColor: Colors.white,
              side: BorderSide(color: active ? _blue : _border),
              labelStyle: TextStyle(
                fontFamily: _fontFamily,
                color: active ? Colors.white : _textSecondary,
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              ),
              onSelected: (_) => context
                  .read<CustomerManagementCubit>()
                  .filterChanged(filter.$1),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.customer});

  final CustomerItem customer;

  @override
  Widget build(BuildContext context) {
    final style = _tierStyle(customer.tier);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () =>
            context.pushNamed(AppRouteName.customerDetail, extra: customer),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: _blueLight,
                child: Text(
                  _initials(customer.name),
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      customer.phone,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  style.label,
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: style.color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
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

class _EmptyCustomers extends StatelessWidget {
  const _EmptyCustomers();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(Icons.people_outline_rounded, color: _textSecondary, size: 44),
          SizedBox(height: 10),
          Text(
            'No customers found',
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

({String label, Color color}) _tierStyle(CustomerTier tier) {
  return switch (tier) {
    CustomerTier.retail => (label: 'Retail', color: _textSecondary),
    CustomerTier.member => (label: 'Member', color: _green),
    CustomerTier.vip => (label: 'VIP', color: _red),
  };
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return '${parts.first.characters.first}${parts.last.characters.first}'
      .toUpperCase();
}
