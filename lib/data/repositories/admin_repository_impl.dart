import 'package:ebike_admin/data/repositories/bike_repository_impl.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/entities/payment_confirmation.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/domain/usecases/notification_history_pager.dart';

class AdminRepositoryImpl implements AdminRepository {
  final FirestoreService source;
  AdminRepositoryImpl(this.source);
  @override
  BikeRepository get bikes => BikeRepositoryImpl(source.bikes);
  @override
  Future<bool> checkAdminCredentials(String username, String password) =>
      source.checkAdminCredentials(username, password);
  @override
  Stream<List<ClientModel>> watchClients() => source.watchClients();
  @override
  Future<ClientModel?> getClient(String id) => source.getClient(id);
  @override
  Future<bool> usernameExists(String username) =>
      source.usernameExists(username);
  @override
  Future<void> createClient(
          {required String username, required String password}) =>
      source.createClient(username: username, password: password);
  @override
  Future<void> updateClient(String id, Map<String, dynamic> fields) =>
      source.updateClient(id, fields);
  @override
  Future<void> setStatus(String id, ClientStatus status) =>
      source.setStatus(id, status);
  @override
  Future<void> setInactive(String id,
          {required bool inactive, required ClientStatus expectedStatus}) =>
      source.setInactive(id,
          inactive: inactive, expectedStatus: expectedStatus);
  @override
  Future<bool> confirmClient(String id, DateTime? reviewedInfoUpdatedAt) =>
      source.confirmClient(id, reviewedInfoUpdatedAt);
  @override
  Future<void> deleteClient(String id,
          {String? expectedUsername, String? expectedBikeNumber}) =>
      source.deleteClient(id,
          expectedUsername: expectedUsername,
          expectedBikeNumber: expectedBikeNumber);
  @override
  Future<PaymentConfirmationResult> confirmPayment(
          String clientId, DateTime expectedPaymentDate) =>
      source.confirmPayment(clientId, expectedPaymentDate);
  @override
  Future<PaymentHistoryPage> loadPaymentHistory(
          {String? clientId,
          String? billingMonth,
          PageCursor? cursor,
          int limit = 30}) =>
      source.loadPaymentHistory(
          clientId: clientId,
          billingMonth: billingMonth,
          cursor: cursor,
          limit: limit);
  @override
  Future<void> sendNotification(
          String clientId, String title, String message) =>
      source.sendNotification(clientId, title, message);
  @override
  Stream<List<ClientNotification>> watchRecentNotifications(
          List<String> clientIds,
          {int limit = 5}) =>
      source.watchRecentNotifications(clientIds, limit: limit);
  @override
  NotificationHistoryPager notificationHistory(List<String> clientIds) =>
      source.notificationHistory(clientIds);
  @override
  Future<int> notificationCount(List<String> clientIds) =>
      source.notificationCount(clientIds);
}
