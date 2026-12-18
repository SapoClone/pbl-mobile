import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/resources/app_colors.dart';
import '../../../common/resources/app_theme.dart';
import '../../../core/di/di.dart';
import '../../../navigation/route_const.dart';
import '../../authentication/data/repository/authentication_repository.dart';
import 'create_tenant_cubit.dart';
import 'create_tenant_state.dart';

const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF8C96A8);
const _fieldBorder = Color(0xFFDDE3EC);

class CreateTenantPage extends StatelessWidget {
  const CreateTenantPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateTenantCubit(
        authenticationRepository: getIt<AuthenticationRepository>(),
      ),
      child: const _CreateTenantView(),
    );
  }
}

class _CreateTenantView extends StatelessWidget {
  const _CreateTenantView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateTenantCubit, CreateTenantState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == CreateTenantStatus.success) {
          context.goNamed(AppRouteName.home);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          automaticallyImplyLeading: false,
          actions: [
            TextButton(
              onPressed: () async {
                await getIt<AuthenticationRepository>().logout();
                if (context.mounted) context.goNamed(AppRouteName.signIn);
              },
              child: const Text('Sign out'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: BlocBuilder<CreateTenantCubit, CreateTenantState>(
                      builder: (context, state) {
                        final cubit = context.read<CreateTenantCubit>();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Icon(
                              Icons.storefront_rounded,
                              size: 64,
                              color: AppColors.brand,
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Create your store',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                color: _textPrimary,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Your account is not connected to a brand yet.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                color: _textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 28),
                            _StoreField(
                              label: 'Store name',
                              hint: 'Ki7 Fashion',
                              icon: Icons.store_outlined,
                              textCapitalization: TextCapitalization.words,
                              onChanged: cubit.nameChanged,
                            ),
                            const SizedBox(height: 16),
                            _StoreField(
                              label: 'Subdomain',
                              hint: 'ki7-fashion',
                              icon: Icons.language_outlined,
                              helperText:
                                  '3–30 lowercase letters, numbers, or hyphens',
                              onChanged: cubit.subdomainChanged,
                            ),
                            const SizedBox(height: 16),
                            _StoreField(
                              label: 'Phone (optional)',
                              hint: '0901234567',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              onChanged: cubit.phoneChanged,
                            ),
                            const SizedBox(height: 16),
                            _StoreField(
                              label: 'Store email (optional)',
                              hint: 'contact@ki7.vn',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              onChanged: cubit.emailChanged,
                            ),
                            const SizedBox(height: 16),
                            _StoreField(
                              label: 'Address (optional)',
                              hint: 'Da Nang',
                              icon: Icons.location_on_outlined,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.done,
                              onChanged: cubit.addressChanged,
                              onSubmitted: (_) => cubit.submit(),
                            ),
                            if (state.errorMessage != null) ...[
                              const SizedBox(height: 14),
                              Text(
                                state.errorMessage!,
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 52,
                              child: FilledButton(
                                onPressed:
                                    state.status ==
                                        CreateTenantStatus.submitting
                                    ? null
                                    : cubit.submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.brand,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.controlRadius,
                                    ),
                                  ),
                                ),
                                child:
                                    state.status ==
                                        CreateTenantStatus.submitting
                                    ? const SizedBox.square(
                                        dimension: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Create store',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StoreField extends StatelessWidget {
  const _StoreField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.onChanged,
    this.helperText,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final IconData icon;
  final ValueChanged<String> onChanged;
  final String? helperText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: const TextStyle(
        fontFamily: AppTheme.fontFamily,
        color: _textPrimary,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        prefixIcon: Icon(icon, color: _textSecondary),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          borderSide: const BorderSide(color: _fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
        ),
      ),
    );
  }
}
