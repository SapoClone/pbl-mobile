import 'package:flutter/material.dart';
import '../../common/resources/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../common/resources/app_theme.dart';
import '../../core/api/api_service.dart';
import '../../core/di/di.dart';
import 'notification_cubit.dart';
import 'notification_state.dart';

const _blue = AppColors.brand;
const _background = AppTheme.background;
const _textPrimary = Color(0xFF13213A);
const _textSecondary = Color(0xFF7E8AA0);
const _border = Color(0xFFE2E8F0);
const _fontFamily = AppTheme.fontFamily;

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => NotificationCubit(apiService: getIt<ApiService>())..load(),
    child: const _NotificationView(),
  );
}

class _NotificationView extends StatelessWidget {
  const _NotificationView();
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NotificationCubit, NotificationState>(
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
              'Notifications',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: _textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              if (state.unreadCount > 0)
                TextButton(
                  onPressed: context.read<NotificationCubit>().markAllRead,
                  child: const Text(
                    'Mark all as read',
                    style: TextStyle(
                      fontFamily: _fontFamily,
                      color: _blue,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          body: state.isLoading && state.items.isEmpty
              ? const Center(child: CircularProgressIndicator(color: _blue))
              : RefreshIndicator(
                  color: _blue,
                  onRefresh: context.read<NotificationCubit>().load,
                  child: state.items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 180),
                            Icon(
                              Icons.notifications_none_rounded,
                              color: _textSecondary,
                              size: 48,
                            ),
                            SizedBox(height: 10),
                            Center(
                              child: Text(
                                'No notifications yet',
                                style: TextStyle(
                                  fontFamily: _fontFamily,
                                  color: _textSecondary,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: state.items.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            indent: 72,
                            color: _border,
                          ),
                          itemBuilder: (context, index) =>
                              _NotificationTile(item: state.items[index]),
                        ),
                ),
        ),
      );
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});
  final AppNotification item;

  @override
  Widget build(BuildContext context) {
    final style = switch (item.kind) {
      NotificationKind.order => (
        Icons.receipt_long_rounded,
        const Color(0xFFFF5A5F),
        const Color(0xFFFFEEEE),
      ),
      NotificationKind.inventory => (
        Icons.warning_amber_rounded,
        const Color(0xFFFF9F1C),
        const Color(0xFFFFF4E3),
      ),
      NotificationKind.branch => (
        Icons.swap_horiz_rounded,
        const Color(0xFF8B5CF6),
        const Color(0xFFF2EDFF),
      ),
      NotificationKind.success => (
        Icons.check_circle_outline_rounded,
        const Color(0xFF20B875),
        const Color(0xFFE8F8F1),
      ),
    };
    return Material(
      color: item.isRead ? Colors.white : AppColors.brandSubtle,
      child: InkWell(
        onTap: () => context.read<NotificationCubit>().markRead(item.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: style.$3,
                  shape: BoxShape.circle,
                ),
                child: Icon(style.$1, color: style.$2, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontFamily: _fontFamily,
                              color: _textPrimary,
                              fontSize: 13,
                              fontWeight: item.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          item.time,
                          style: const TextStyle(
                            fontFamily: _fontFamily,
                            color: _textSecondary,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      style: const TextStyle(
                        fontFamily: _fontFamily,
                        color: _textSecondary,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (!item.isRead) ...[
                const SizedBox(width: 8),
                const Padding(
                  padding: EdgeInsets.only(top: 21),
                  child: CircleAvatar(radius: 4, backgroundColor: _blue),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
