import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../core/di/di.dart';
import '../../core/api/api_service.dart';
import '../../navigation/route_const.dart';
import '../authentication/data/repository/authentication_repository.dart';
import 'profile_cubit.dart';
import 'profile_state.dart';

const _blue = AppColors.brand;
const _blueLight = AppColors.brandLight;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF13213A);
const _textSecondary = Color(0xFF7E8AA0);
const _border = Color(0xFFE2E8F0);
const _red = Color(0xFFFF5A5F);
const _fontFamily = AppTheme.fontFamily;

ProfileCubit _createCubit() => ProfileCubit(
  authenticationRepository: getIt<AuthenticationRepository>(),
  apiService: getIt<ApiService>(),
);

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => _createCubit()..load(),
    child: const _ProfileView(),
  );
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();
  @override
  Widget build(BuildContext context) => BlocBuilder<ProfileCubit, ProfileState>(
    builder: (context, state) => Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Account',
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
          if (state.isLoading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 14),
          ],
          if (state.errorMessage != null) ...[
            Text(
              state.errorMessage!,
              style: const TextStyle(
                fontFamily: _fontFamily,
                color: _red,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 14),
          ],
          Container(
            padding: const EdgeInsets.all(14),
            decoration: _decoration,
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: _blueLight,
                  child: Icon(Icons.person_rounded, color: _blue, size: 32),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.name, style: _titleStyle),
                      const SizedBox(height: 4),
                      Text(
                        state.role,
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
          ),
          const SizedBox(height: 14),
          _InfoRow(label: 'Business', value: state.storeName),
          _InfoRow(label: 'Current branch', value: state.branch),
          const SizedBox(height: 14),
          if (context.read<ProfileCubit>().canManageMultipleBranches)
            _ActionTile(
              icon: Icons.swap_horiz_rounded,
              title: 'Switch branch',
              onTap: () async {
                final branch = await context.pushNamed<String>(
                  AppRouteName.changeBranch,
                );
                if (branch != null && context.mounted) {
                  context.read<ProfileCubit>()
                    ..branchChanged(branch)
                    ..confirmBranch();
                  context.goNamed(AppRouteName.home);
                }
              },
            ),
          _ActionTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            trailing: Switch(
              value: state.notificationsEnabled,
              activeThumbColor: _blue,
              onChanged: context.read<ProfileCubit>().notificationsChanged,
            ),
            onTap: () => context.pushNamed(AppRouteName.notifications),
          ),
          _ActionTile(
            icon: Icons.lock_outline_rounded,
            title: 'Change password',
            onTap: () => context.pushNamed(AppRouteName.changePassword),
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.logout_rounded,
            title: 'Sign out',
            color: _red,
            onTap: () async {
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Sign out?'),
                  content: const Text(
                    'Are you sure you want to sign out of your account?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              );
              if (shouldLogout == true && context.mounted) {
                await context.read<ProfileCubit>().logout();
                if (context.mounted) context.goNamed(AppRouteName.signIn);
              }
            },
          ),
        ],
      ),
    ),
  );
}

class ChangeBranchPage extends StatelessWidget {
  const ChangeBranchPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => _createCubit(),
    child: BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) => Scaffold(
        backgroundColor: _background,
        appBar: _subAppBar(context, 'Switch branch'),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Container(
                decoration: _decoration,
                child: RadioGroup<String>(
                  groupValue: state.branch,
                  onChanged: (value) {
                    if (value != null) {
                      context.read<ProfileCubit>().branchChanged(value);
                    }
                  },
                  child: Column(
                    children: state.branches
                        .map(
                          (branch) => RadioListTile<String>(
                            value: branch,
                            activeColor: _blue,
                            title: Text(branch, style: _titleStyle),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    context.read<ProfileCubit>().confirmBranch();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Switched to the ${state.branch} branch.',
                        ),
                      ),
                    );
                    context.pop(state.branch);
                  },
                  style: FilledButton.styleFrom(backgroundColor: _blue),
                  child: const Text('Confirm'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => _createCubit(),
    child: BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final cubit = context.read<ProfileCubit>();
        return Scaffold(
          backgroundColor: _background,
          appBar: _subAppBar(context, 'Change password'),
          body: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              _PasswordField(
                label: 'Current password',
                onChanged: cubit.currentPasswordChanged,
              ),
              const SizedBox(height: 12),
              _PasswordField(
                label: 'New password',
                onChanged: cubit.newPasswordChanged,
              ),
              const SizedBox(height: 12),
              _PasswordField(
                label: 'Confirm password',
                onChanged: cubit.confirmPasswordChanged,
              ),
              if (state.passwordError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    state.passwordError!,
                    style: const TextStyle(
                      fontFamily: _fontFamily,
                      color: _red,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    if (await cubit.changePassword() && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Password changed successfully.'),
                        ),
                      );
                      context.pop();
                    }
                  },
                  style: FilledButton.styleFrom(backgroundColor: _blue),
                  child: const Text('Change password'),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.label, required this.onChanged});
  final String label;
  final ValueChanged<String> onChanged;
  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool obscure = true;
  @override
  Widget build(BuildContext context) => TextField(
    obscureText: obscure,
    onChanged: widget.onChanged,
    decoration: InputDecoration(
      labelText: widget.label,
      filled: true,
      fillColor: Colors.white,
      suffixIcon: IconButton(
        onPressed: () => setState(() => obscure = !obscure),
        icon: Icon(
          obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        borderSide: const BorderSide(color: _blue),
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: _border)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: _fontFamily,
              color: _textPrimary,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: _textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
    this.color = _textPrimary,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color color;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: _fontFamily,
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right_rounded, color: _textSecondary),
          ],
        ),
      ),
    ),
  );
}

AppBar _subAppBar(BuildContext context, String title) => AppBar(
  backgroundColor: Colors.white,
  surfaceTintColor: Colors.white,
  leading: IconButton(
    onPressed: () => context.pop(),
    icon: const Icon(Icons.arrow_back_rounded),
  ),
  title: Text(
    title,
    style: const TextStyle(
      fontFamily: _fontFamily,
      color: _textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
  ),
);
const _titleStyle = TextStyle(
  fontFamily: _fontFamily,
  color: _textPrimary,
  fontSize: 14,
  fontWeight: FontWeight.w700,
);
final _decoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
  border: Border.all(color: _border),
);
