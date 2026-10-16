import 'package:flutter_bloc/flutter_bloc.dart';

import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(const NotificationState());

  Future<void> load() async {
    emit(state.copyWith(isLoading: true));
    await Future<void>.delayed(const Duration(milliseconds: 250));
    emit(
      state.copyWith(
        isLoading: false,
        items: const [
          AppNotification(
            id: '1',
            title: 'Đơn hàng mới',
            message: 'Đơn #HD001 từ Shopee',
            time: '2 phút trước',
            kind: NotificationKind.order,
          ),
          AppNotification(
            id: '2',
            title: 'Tồn kho thấp',
            message: 'Áo Polo Black chỉ còn 3 sản phẩm',
            time: '19 phút trước',
            kind: NotificationKind.inventory,
          ),
          AppNotification(
            id: '3',
            title: 'Chuyển kho',
            message: 'Chi nhánh Hải Châu gửi hàng tới bạn',
            time: '1 giờ trước',
            kind: NotificationKind.branch,
          ),
          AppNotification(
            id: '4',
            title: 'Đơn hoàn tất',
            message: 'Đơn #HD002 đã hoàn thành',
            time: '2 giờ trước',
            kind: NotificationKind.success,
            isRead: true,
          ),
        ],
      ),
    );
  }

  void markRead(String id) => emit(
    state.copyWith(
      items: state.items
          .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
          .toList(growable: false),
    ),
  );

  void markAllRead() => emit(
    state.copyWith(
      items: state.items
          .map((item) => item.copyWith(isRead: true))
          .toList(growable: false),
    ),
  );
}
