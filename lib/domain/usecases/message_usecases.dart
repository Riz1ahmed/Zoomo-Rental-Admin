import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/usecases/notification_history_pager.dart';

class MessageUseCases {
  final MessageRepository repository;
  const MessageUseCases(this.repository);
  Future<void> send(String clientId, String title, String message) =>
      repository.sendNotification(clientId, title.trim(), message.trim());
  Stream<List<ClientNotification>> watchRecent(List<String> clientIds) =>
      repository.watchRecentNotifications(clientIds);
  NotificationHistoryPager history(List<String> clientIds) =>
      repository.notificationHistory(clientIds);
  Future<int> count(List<String> clientIds) =>
      repository.notificationCount(clientIds);
}
