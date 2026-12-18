import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/auth_form_widgets.dart';
import '../../../core/api/api_service.dart';
import '../../../core/di/di.dart';
import '../../../navigation/route_const.dart';
import 'forgot_password_cubit.dart';
import 'forgot_password_state.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({this.initialEmail = '', super.key});

  final String initialEmail;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ForgotPasswordCubit(
        apiService: getIt<ApiService>(),
        email: initialEmail,
      ),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatelessWidget {
  const _ForgotPasswordView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ForgotPasswordStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'If the account exists, a reset link has been sent.',
              ),
            ),
          );
          context.pushNamed(AppRouteName.resetPassword, extra: '');
        }
      },
      child: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
        builder: (context, state) {
          final cubit = context.read<ForgotPasswordCubit>();
          return AuthFormScaffold(
            title: 'Forgot password',
            description:
                'Enter your email to receive password reset instructions.',
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed(AppRouteName.signIn);
              }
            },
            children: [
              AuthTextField(
                hintText: 'Email',
                prefixIcon: Icons.email_outlined,
                initialValue: state.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onChanged: cubit.emailChanged,
                onSubmitted: (_) => cubit.submit(),
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                AuthErrorText(state.errorMessage!),
              ],
              const SizedBox(height: 24),
              AuthPrimaryButton(
                label: 'Send request',
                isLoading: state.status == ForgotPasswordStatus.submitting,
                onPressed: cubit.submit,
              ),
            ],
          );
        },
      ),
    );
  }
}
