import 'package:flutter/material.dart';
import '../../../common/resources/app_colors.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/resources/app_theme.dart';
import '../product_management_state.dart';
import 'product_editor_cubit.dart';
import 'product_editor_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF13213A);
const _textSecondary = Color(0xFF7E8AA0);
const _border = Color(0xFFE2E8F0);
const _fontFamily = AppTheme.fontFamily;

class ProductEditorPage extends StatelessWidget {
  const ProductEditorPage({super.key, this.product});

  final ProductItem? product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductEditorCubit(product: product),
      child: _ProductEditorView(product: product),
    );
  }
}

class _ProductEditorView extends StatelessWidget {
  const _ProductEditorView({this.product});

  final ProductItem? product;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductEditorCubit, ProductEditorState>(
      builder: (context, state) {
        final cubit = context.read<ProductEditorCubit>();
        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            backgroundColor: _background,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.close_rounded),
            ),
            title: Text(
              product == null ? 'Add product' : 'Edit product',
              style: const TextStyle(
                fontFamily: _fontFamily,
                color: _textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: _border),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            children: [
              const _SectionTitle('Basic information'),
              const SizedBox(height: 10),
              _FormCard(
                children: [
                  _InputField(
                    label: 'Product name',
                    initialValue: state.name,
                    hintText: 'e.g. Basic cotton T-shirt',
                    errorText: state.nameError,
                    onChanged: cubit.nameChanged,
                  ),
                  const SizedBox(height: 15),
                  _InputField(
                    label: 'SKU',
                    initialValue: state.sku,
                    hintText: 'e.g. TS-BASIC-WH-M',
                    errorText: state.skuError,
                    textCapitalization: TextCapitalization.characters,
                    onChanged: cubit.skuChanged,
                  ),
                  const SizedBox(height: 15),
                  const _FieldLabel('Category'),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    initialValue: state.category,
                    items:
                        const [
                              'T-shirts',
                              'Shirts',
                              'Jeans',
                              'Dresses',
                              'Accessories',
                            ]
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) cubit.categoryChanged(value);
                    },
                    decoration: _inputDecoration(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _SectionTitle('Pricing and inventory'),
              const SizedBox(height: 10),
              _FormCard(
                children: [
                  _InputField(
                    label: 'Selling price (VND)',
                    initialValue: state.price,
                    hintText: '0',
                    errorText: state.priceError,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: cubit.priceChanged,
                  ),
                  const SizedBox(height: 15),
                  _InputField(
                    label: 'Opening stock',
                    initialValue: state.stock,
                    hintText: '0',
                    errorText: state.stockError,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: cubit.stockChanged,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _FormCard(
                children: [
                  SwitchListTile.adaptive(
                    value: state.isActive,
                    onChanged: cubit.activeChanged,
                    activeTrackColor: _blue,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Active product',
                      style: TextStyle(
                        fontFamily: _fontFamily,
                        color: _textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'The product can be sold on active sales channels.',
                      style: TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _border)),
              ),
              child: SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: () {
                    final result = cubit.submit();
                    if (result != null) context.pop(result);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: _blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppTheme.controlRadius,
                      ),
                    ),
                  ),
                  child: Text(
                    product == null ? 'Create product' : 'Save changes',
                    style: const TextStyle(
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: _fontFamily,
        color: _textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _border),
      ),
      child: Column(children: children),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.label,
    required this.initialValue,
    required this.hintText,
    required this.onChanged,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final String initialValue;
  final String hintText;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 7),
        TextFormField(
          initialValue: initialValue,
          cursorColor: _blue,
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: _textPrimary,
            fontSize: 14,
          ),
          onChanged: onChanged,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          decoration: _inputDecoration(
            hintText: hintText,
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: _fontFamily,
          color: _textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration({String? hintText, String? errorText}) {
  return InputDecoration(
    hintText: hintText,
    errorText: errorText,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: _border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: _blue, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
  );
}
