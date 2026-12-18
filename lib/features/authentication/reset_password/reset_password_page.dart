import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/auth_form_widgets.dart';
import '../../../core/api/api_service.dart';
import '../../../core/di/di.dart';
import '../../../navigation/route_const.dart';
import 'reset_password_cubit.dart';
import 'reset_password_state.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({required this.token, super.key});

  final String token;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ResetPasswordCubit(token: token, apiService: getIt<ApiService>()),
      child: const _ResetPasswordView(),
    );
  }
}

class _ResetPasswordView extends StatelessWidget {
  const _ResetPasswordView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResetPasswordCubit, ResetPasswordState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ResetPasswordStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password reset successfully!')),
          );
          context.goNamed(AppRouteName.signIn);
        }
      },
      child: BlocBuilder<ResetPasswordCubit, ResetPasswordState>(
        builder: (context, state) {
          final cubit = context.read<ResetPasswordCubit>();
          return AuthFormScaffold(
            title: 'Reset password',
            description:
                'Open the password reset email, copy the token from its link, and paste it below. Then choose a new password.',
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed(AppRouteName.forgotPassword);
              }
            },
            children: [
              if (state.token.isEmpty) ...[
                AuthTextField(
                  hintText: 'Reset token from email link',
                  prefixIcon: Icons.key_outlined,
                  textInputAction: TextInputAction.next,
                  onChanged: cubit.tokenChanged,
                ),
                const SizedBox(height: 16),
              ],
              AuthTextField(
                hintText: 'New password',
                prefixIcon: Icons.lock_outline,
                obscureText: state.obscurePassword,
                textInputAction: TextInputAction.next,
                onChanged: cubit.passwordChanged,
                suffixIcon: IconButton(
                  tooltip: state.obscurePassword
                      ? 'Show password'
                      : 'Hide password',
                  onPressed: cubit.togglePasswordVisibility,
                  icon: Icon(
                    state.obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 22,
                    color: authTextSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AuthTextField(
                hintText: 'Confirm new password',
                prefixIcon: Icons.lock_reset_outlined,
                obscureText: state.obscureConfirmPassword,
                textInputAction: TextInputAction.done,
                onChanged: cubit.confirmPasswordChanged,
                onSubmitted: (_) => cubit.submit(),
                suffixIcon: IconButton(
                  tooltip: state.obscureConfirmPassword
                      ? 'Show password'
                      : 'Hide password',
                  onPressed: cubit.toggleConfirmPasswordVisibility,
                  icon: Icon(
                    state.obscureConfirmPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 22,
                    color: authTextSecondary,
                  ),
                ),
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                AuthErrorText(state.errorMessage!),
              ],
              const SizedBox(height: 24),
              AuthPrimaryButton(
                label: 'Reset password',
                isLoading: state.status == ResetPasswordStatus.submitting,
                onPressed: cubit.submit,
              ),
            ],
          );
        },
      ),
    );
  }
}
