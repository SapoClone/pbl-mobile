import 'package:flutter/material.dart';
import '../../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/resources/app_theme.dart';
import 'stocktake_cubit.dart';
import 'stocktake_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF7C899F);
const _border = Color(0xFFE2E8F0);
const _green = Color(0xFF20B875);
const _red = Color(0xFFFF5A5F);
const _orange = Color(0xFFFF8A3D);
const _fontFamily = AppTheme.fontFamily;

class StocktakeConfirmationPage extends StatelessWidget {
  const StocktakeConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) => const _StocktakeConfirmationView();
}

class _StocktakeConfirmationView extends StatelessWidget {
  const _StocktakeConfirmationView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StocktakeCubit, StocktakeState>(
      listenWhen: (previous, current) =>
          previous.isSubmitted != current.isSubmitted && current.isSubmitted,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stocktake results confirmed.')),
        );
        context.pop();
      },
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
            title: const Text(
              'Confirm stocktake',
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7EA),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFE1AE)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: _orange),
                    const SizedBox(width: 8),
                    Text(
                      '${state.discrepancyCount} SKUs have discrepancies',
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  children: state.lines.indexed.map((entry) {
                    final line = entry.$2;
                    final difference = line.difference;
                    final color = difference > 0
                        ? _green
                        : difference < 0
                        ? _red
                        : _textSecondary;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: entry.$1 == state.lines.length - 1
                            ? null
                            : const Border(bottom: BorderSide(color: _border)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.sku,
                                  style: const TextStyle(
                                    fontFamily: _fontFamily,
                                    color: _textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'System: ${line.expected}  •  Actual: ${line.actual}',
                                  style: const TextStyle(
                                    fontFamily: _fontFamily,
                                    color: _textSecondary,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: line.actual == 0
                                    ? null
                                    : () => context
                                          .read<StocktakeCubit>()
                                          .countChanged(
                                            entry.$1,
                                            line.actual - 1,
                                          ),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(
                                '${line.actual}',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => context
                                    .read<StocktakeCubit>()
                                    .countChanged(entry.$1, line.actual + 1),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              if (state.errorMessage != null) ...[
                Text(state.errorMessage!, style: const TextStyle(color: _red)),
                const SizedBox(height: 10),
              ],
              const Text(
                'Notes (optional)',
                style: TextStyle(
                  fontFamily: _fontFamily,
                  color: _textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                maxLines: 4,
                cursorColor: _blue,
                style: const TextStyle(
                  fontFamily: _fontFamily,
                  color: _textPrimary,
                  fontSize: 14,
                ),
                onChanged: context.read<StocktakeCubit>().noteChanged,
                decoration: InputDecoration(
                  hintText: 'Enter notes...',
                  filled: true,
                  fillColor: Colors.white,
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
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _border)),
              ),
              child: SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: state.isSubmitting || state.lines.isEmpty
                      ? null
                      : context.read<StocktakeCubit>().confirm,
                  style: FilledButton.styleFrom(backgroundColor: _blue),
                  child: Text(
                    state.isSubmitting ? 'Saving…' : 'Confirm',
                    style: TextStyle(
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
