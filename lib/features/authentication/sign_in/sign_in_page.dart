import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/resources/app_colors.dart';
import '../../../common/resources/app_theme.dart';
import '../../../core/di/di.dart';
import '../../../core/storage/storage_repository.dart';
import '../../../navigation/route_const.dart';
import '../data/repository/authentication_repository.dart';
import 'sign_in_cubit.dart';
import 'sign_in_state.dart';

const _brandBlue = AppColors.brand;
const _brandBlueDark = AppColors.brandDark;
const _textPrimary = Color(0xFF17233C);
const _textSecondary = Color(0xFF8C96A8);
const _fieldBorder = Color(0xFFDDE3EC);
const _fontFamily = AppTheme.fontFamily;

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignInCubit(
        authenticationRepository: getIt<AuthenticationRepository>(),
        storageRepository: getIt<StorageRepository>(),
      )..loadRememberedCredentials(),
      child: const _SignInView(),
    );
  }
}

class _SignInView extends StatefulWidget {
  const _SignInView();

  @override
  State<_SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<_SignInView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignInCubit, SignInState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == SignInStatus.success) {
          context.goNamed(
            state.needsTenantSetup
                ? AppRouteName.createTenant
                : AppRouteName.home,
          );
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarContrastEnforced: false,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = (constraints.maxWidth * 0.07).clamp(
                  20.0,
                  32.0,
                );
                final topSpacing = (constraints.maxHeight * 0.13).clamp(
                  64.0,
                  112.0,
                );
                final sectionSpacing = (constraints.maxHeight * 0.045).clamp(
                  28.0,
                  42.0,
                );
                final logoSize = (constraints.maxWidth * 0.18).clamp(
                  64.0,
                  78.0,
                );
                final fieldHeight = (constraints.maxWidth * 0.145).clamp(
                  54.0,
                  62.0,
                );
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 32,
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: BlocBuilder<SignInCubit, SignInState>(
                          builder: (context, state) {
                            final cubit = context.read<SignInCubit>();
                            if (_emailController.text != state.email) {
                              _emailController.value = TextEditingValue(
                                text: state.email,
                                selection: TextSelection.collapsed(
                                  offset: state.email.length,
                                ),
                              );
                            }
                            if (_passwordController.text != state.password) {
                              _passwordController.value = TextEditingValue(
                                text: state.password,
                                selection: TextSelection.collapsed(
                                  offset: state.password.length,
                                ),
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(height: topSpacing),
                                _OmniRetailLogo(size: logoSize),
                                SizedBox(height: sectionSpacing),
                                const Text(
                                  'Sign in',
                                  style: TextStyle(
                                    fontFamily: _fontFamily,
                                    color: _textPrimary,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Welcome back',
                                  style: TextStyle(
                                    fontFamily: _fontFamily,
                                    color: _textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 28),
                                SizedBox(
                                  height: fieldHeight,
                                  child: TextField(
                                    controller: _emailController,
                                    style: const TextStyle(
                                      fontFamily: _fontFamily,
                                      color: _textPrimary,
                                      fontSize: 15,
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    onChanged: cubit.emailChanged,
                                    decoration: _inputDecoration(
                                      hint: 'Email or phone number',
                                      icon: Icons.email_outlined,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: fieldHeight,
                                  child: TextField(
                                    controller: _passwordController,
                                    style: const TextStyle(
                                      fontFamily: _fontFamily,
                                      color: _textPrimary,
                                      fontSize: 15,
                                    ),
                                    obscureText: state.obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    onChanged: cubit.passwordChanged,
                                    onSubmitted: (_) => cubit.submit(),
                                    decoration:
                                        _inputDecoration(
                                          hint: 'Password',
                                          icon: Icons.lock_outline,
                                        ).copyWith(
                                          suffixIcon: IconButton(
                                            tooltip: state.obscurePassword
                                                ? 'Show password'
                                                : 'Hide password',
                                            onPressed:
                                                cubit.togglePasswordVisibility,
                                            icon: Icon(
                                              state.obscurePassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                        .visibility_off_outlined,
                                              size: 22,
                                              color: _textSecondary,
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _SignInOptions(
                                  rememberMe: state.rememberMe,
                                  onRememberChanged: cubit.rememberMeChanged,
                                  onForgotPassword: () => context.pushNamed(
                                    AppRouteName.forgotPassword,
                                    extra: state.email.trim(),
                                  ),
                                ),
                                if (state.errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    state.errorMessage!,
                                    style: const TextStyle(
                                      fontFamily: _fontFamily,
                                      color: Colors.redAccent,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 24),
                                _GradientButton(
                                  label: 'Sign in',
                                  isLoading:
                                      state.status == SignInStatus.submitting,
                                  onPressed: cubit.submit,
                                ),
                                const SizedBox(height: 34),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const Text(
                                      "Don't have an account?",
                                      style: TextStyle(
                                        fontFamily: _fontFamily,
                                        color: _textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          context.goNamed(AppRouteName.signUp),
                                      child: const Text(
                                        'Sign up',
                                        style: TextStyle(
                                          fontFamily: _fontFamily,
                                          color: _brandBlue,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _OmniRetailLogo extends StatelessWidget {
  const _OmniRetailLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: size + 8,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Icon(
                  Icons.shopping_bag_rounded,
                  size: size,
                  color: _brandBlue,
                ),
              ),
              Positioned(
                right: -3,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_rounded,
                    size: size * 0.36,
                    color: _brandBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'OmniRetail',
          style: TextStyle(
            fontFamily: _fontFamily,
            color: _brandBlue,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SignInOptions extends StatelessWidget {
  const _SignInOptions({
    required this.rememberMe,
    required this.onRememberChanged,
    required this.onForgotPassword,
  });

  final bool rememberMe;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: Checkbox(
            value: rememberMe,
            activeColor: _brandBlue,
            side: const BorderSide(color: _textSecondary, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            onChanged: (value) => onRememberChanged(value ?? false),
          ),
        ),
        const SizedBox(width: 9),
        const Expanded(
          child: Text(
            'Remember me',
            maxLines: 2,
            style: TextStyle(
              fontFamily: _fontFamily,
              color: _textPrimary,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: onForgotPassword,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Forgot password?',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: _fontFamily,
              color: _brandBlue,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        gradient: const LinearGradient(colors: [_brandBlue, _brandBlueDark]),
      ),
      child: SizedBox(
        height: 52,
        child: FilledButton(
          onPressed: isLoading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.controlRadius),
            ),
          ),
          child: isLoading
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontFamily: _fontFamily,
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration({
  required String hint,
  required IconData icon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontFamily: _fontFamily,
      color: _textSecondary,
      fontSize: 15,
    ),
    prefixIcon: Icon(icon, size: 23, color: _textSecondary),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    filled: true,
    fillColor: Colors.white,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      borderSide: const BorderSide(color: _fieldBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      borderSide: const BorderSide(color: _brandBlue, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
  );
}
