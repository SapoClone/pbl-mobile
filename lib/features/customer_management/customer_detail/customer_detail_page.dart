import 'package:flutter/material.dart';
import '../../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../common/resources/app_theme.dart';
import '../../../core/api/api_service.dart';
import '../../../core/di/di.dart';
import '../customer_management_state.dart';
import 'customer_detail_cubit.dart';
import 'customer_detail_state.dart';

const _blue = AppColors.brand;
const _blueLight = AppColors.brandLight;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _orange = Color(0xFFFF8A3D);
const _fontFamily = AppTheme.fontFamily;

class CustomerDetailPage extends StatelessWidget {
  const CustomerDetailPage({super.key, required this.customer});

  final CustomerItem customer;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          CustomerDetailCubit(customer, apiService: getIt<ApiService>())
            ..load(),
      child: const _CustomerDetailView(),
    );
  }
}

class _CustomerDetailView extends StatelessWidget {
  const _CustomerDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerDetailCubit, CustomerDetailState>(
      builder: (context, state) {
        final customer = state.customer;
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
              'Customer details',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: _textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.call_outlined, color: _blue),
              ),
            ],
          ),
          body: state.status == CustomerDetailStatus.loading
              ? const Center(child: CircularProgressIndicator(color: _blue))
              : state.status == CustomerDetailStatus.failure
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? 'Unable to load customer.'),
                      TextButton(
                        onPressed: context.read<CustomerDetailCubit>().load,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                  children: [
                    _ProfileCard(customer: customer),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _MetricCard(
                            label: 'Total spent',
                            value:
                                'VND ${NumberFormat.compact(locale: 'en').format(customer.totalSpent)}',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MetricCard(
                            label: 'Orders',
                            value: '${customer.orderCount}',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MetricCard(
                            label: 'Points',
                            value: '${customer.points}',
                          ),
                        ),
                      ],
                    ),
                    if (state.savedNote != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: _border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.note_alt_outlined,
                              color: _orange,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                state.savedNote!,
                                style: const TextStyle(
                                  fontFamily: _fontFamily,
                                  color: _textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text('Purchase history', style: _sectionTitle),
                    const SizedBox(height: 9),
                    _OrderHistoryCard(orders: state.orders),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: () => _showNoteSheet(context),
                        style: FilledButton.styleFrom(backgroundColor: _blue),
                        child: const Text(
                          'Add note',
                          style: TextStyle(
                            fontFamily: _fontFamily,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _showNoteSheet(BuildContext context) async {
    final cubit = context.read<CustomerDetailCubit>()..noteChanged('');
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const _NoteSheet()),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Customer note saved.')));
    }
  }
}

class _NoteSheet extends StatelessWidget {
  const _NoteSheet();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerDetailCubit, CustomerDetailState>(
      builder: (context, state) {
        final cubit = context.read<CustomerDetailCubit>();
        return Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            18,
            18,
            MediaQuery.viewInsetsOf(context).bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add note', style: _sectionTitle),
              const SizedBox(height: 12),
              TextField(
                autofocus: true,
                maxLines: 4,
                onChanged: cubit.noteChanged,
                cursorColor: _blue,
                style: const TextStyle(
                  fontFamily: _fontFamily,
                  color: _textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter a note about this customer...',
                  hintStyle: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 13,
                  ),
                  errorText: state.noteError,
                  errorStyle: const TextStyle(
                    fontFamily: _fontFamily,
                    color: Colors.redAccent,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                    borderSide: const BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                    borderSide: const BorderSide(color: _blue, width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                    borderSide: const BorderSide(color: Colors.redAccent),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                    borderSide: const BorderSide(
                      color: Colors.redAccent,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    if (await cubit.saveNoteRemotely() && context.mounted) {
                      Navigator.pop(context, true);
                    }
                  },
                  style: FilledButton.styleFrom(backgroundColor: _blue),
                  child: const Text('Save note'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.customer});

  final CustomerItem customer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration,
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: _blueLight,
            child: Icon(Icons.person_rounded, color: _blue, size: 34),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.name, style: _sectionTitle),
                const SizedBox(height: 5),
                Text(
                  customer.tier == CustomerTier.vip
                      ? 'VIP GOLD${customer.id.substring(2)}'
                      : customer.id,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _orange,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  customer.email,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.all(10),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              fontFamily: _fontFamily,
              color: _textSecondary,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            style: const TextStyle(
              fontFamily: _fontFamily,
              color: _textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  const _OrderHistoryCard({required this.orders});

  final List<CustomerOrderHistory> orders;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.decimalPattern('en');
    return Container(
      decoration: _cardDecoration,
      child: Column(
        children: orders.indexed.map((entry) {
          final order = entry.$2;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
            decoration: BoxDecoration(
              border: entry.$1 == orders.length - 1
                  ? null
                  : const Border(bottom: BorderSide(color: _border)),
            ),
            child: Row(
              children: [
                Expanded(child: Text(order.code, style: _sectionTitle)),
                Text(
                  'VND ${format.format(order.amount)}',
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 13),
                Text(
                  order.date,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: _textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

const _sectionTitle = TextStyle(
  fontFamily: _fontFamily,
  color: _textPrimary,
  fontSize: 13,
  fontWeight: FontWeight.w700,
);
final _cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
  border: Border.all(color: _border),
);
