import 'package:equatable/equatable.dart';

enum NotificationKind { order, inventory, branch, success }

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.kind,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String time;
  final NotificationKind kind;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    title: title,
    message: message,
    time: time,
    kind: kind,
    isRead: isRead ?? this.isRead,
  );

  @override
  List<Object> get props => [id, title, message, time, kind, isRead];
}

class NotificationState extends Equatable {
  const NotificationState({
    this.isLoading = false,
    this.items = const [],
    this.errorMessage,
  });

  final bool isLoading;
  final List<AppNotification> items;
  final String? errorMessage;
  int get unreadCount => items.where((item) => !item.isRead).length;

  NotificationState copyWith({
    bool? isLoading,
    List<AppNotification>? items,
    String? errorMessage,
    bool clearError = false,
  }) => NotificationState(
    isLoading: isLoading ?? this.isLoading,
    items: items ?? this.items,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [isLoading, items, errorMessage];
}
