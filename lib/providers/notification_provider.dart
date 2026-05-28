import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });
}

class NotificationState {
  final List<AppNotification> all;
  final AppNotification? currentBanner;
  final int unreadCount;

  const NotificationState({
    this.all = const [],
    this.currentBanner,
    this.unreadCount = 0,
  });

  NotificationState copyWith({
    List<AppNotification>? all,
    AppNotification? currentBanner,
    bool clearBanner = false,
    int? unreadCount,
  }) =>
      NotificationState(
        all: all ?? this.all,
        currentBanner: clearBanner ? null : (currentBanner ?? this.currentBanner),
        unreadCount: unreadCount ?? this.unreadCount,
      );
}

class NotificationNotifier extends Notifier<NotificationState> {
  static const _uuid = Uuid();

  @override
  NotificationState build() => const NotificationState();

  void show(String title, String body) {
    final n = AppNotification(
      id: _uuid.v4(),
      title: title,
      body: body,
      createdAt: DateTime.now(),
    );
    final updated = [n, ...state.all];
    state = state.copyWith(
      all: updated,
      currentBanner: n,
      unreadCount: state.unreadCount + 1,
    );
    // Auto-dismiss banner after 4 seconds
    Future.delayed(const Duration(seconds: 4), dismissBanner);
  }

  void dismissBanner() {
    state = state.copyWith(clearBanner: true);
  }

  void clearUnread() {
    state = state.copyWith(unreadCount: 0);
  }
}

final notificationProvider =
    NotifierProvider<NotificationNotifier, NotificationState>(
  NotificationNotifier.new,
);
