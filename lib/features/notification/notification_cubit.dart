import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_parsing.dart';
import '../../core/api/api_service.dart';
import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit({ApiService? apiService})
    : _apiService = apiService,
      super(const NotificationState());

  final ApiService? _apiService;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    if (_apiService != null) {
      try {
        final response = await _apiService.getNotifications();
        final items = apiItems(response)
            .map((raw) {
              final type = apiString(raw, ['type', 'refType']).toLowerCase();
              final kind = type.contains('stock') || type.contains('inventory')
                  ? NotificationKind.inventory
                  : type.contains('branch') || type.contains('transfer')
                  ? NotificationKind.branch
                  : type.contains('complete') || type.contains('success')
                  ? NotificationKind.success
                  : NotificationKind.order;
              return AppNotification(
                id: apiString(raw, ['id']),
                title: apiString(raw, ['title']),
                message: apiString(raw, ['body', 'message']),
                time: apiString(raw, ['createdAt']),
                kind: kind,
                isRead: raw['isRead'] == true,
              );
            })
            .toList(growable: false);
        emit(state.copyWith(isLoading: false, items: items));
      } catch (error) {
        emit(state.copyWith(isLoading: false, errorMessage: apiError(error)));
      }
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    emit(
      state.copyWith(
        isLoading: false,
        items: const [
          AppNotification(
            id: '1',
            title: 'New order',
            message: 'Order #HD001 from Shopee',
            time: '2 minutes ago',
            kind: NotificationKind.order,
          ),
          AppNotification(
            id: '2',
            title: 'Low stock',
            message: 'Only 3 Black Polo Shirts left',
            time: '19 minutes ago',
            kind: NotificationKind.inventory,
          ),
          AppNotification(
            id: '3',
            title: 'Stock transfer',
            message: 'Downtown branch sent stock to your location',
            time: '1 hour ago',
            kind: NotificationKind.branch,
          ),
          AppNotification(
            id: '4',
            title: 'Order completed',
            message: 'Order #HD002 has been completed',
            time: '2 hours ago',
            kind: NotificationKind.success,
            isRead: true,
          ),
        ],
      ),
    );
  }

  void markRead(String id) {
    _apiService?.markNotificationRead(id).catchError((_) {});
    emit(
      state.copyWith(
        items: state.items
            .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
            .toList(growable: false),
      ),
    );
  }

  void markAllRead() {
    _apiService?.markAllNotificationsRead().catchError((_) {});
    emit(
      state.copyWith(
        items: state.items
            .map((item) => item.copyWith(isRead: true))
            .toList(growable: false),
      ),
    );
  }
}
