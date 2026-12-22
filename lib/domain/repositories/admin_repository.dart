import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/entities/payment_confirmation.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/usecases/notification_history_pager.dart';

abstract interface class AuthRepository {
  Future<bool> checkAdminCredentials(String username, String password);
}

abstract interface class ClientRepository {
  Stream<List<ClientModel>> watchClients();
  Future<ClientModel?> getClient(String id);
  Future<bool> usernameExists(String username);
  Future<void> createClient({
    required String username,
    required String password,
  });
  Future<void> updateClient(String id, Map<String, dynamic> fields);
  Future<bool> setStatus(String id, ClientStatus status);
  Future<bool> setInactive(
    String id, {
    required bool inactive,
    required ClientStatus expectedStatus,
  });
  Future<bool> confirmClient(String id, DateTime? reviewedInfoUpdatedAt);
  Future<void> deleteClient(
    String id, {
    String? expectedUsername,
    String? expectedBikeNumber,
  });
}

abstract interface class PaymentRepository {
  Future<PaymentConfirmationResult> confirmPayment(
    String clientId,
    DateTime expectedPaymentDate,
  );
  Future<PaymentHistoryPage> loadPaymentHistory({
    String? clientId,
    String? billingMonth,
    PageCursor? cursor,
    int limit = 30,
  });
}

abstract interface class MessageRepository {
  Future<void> sendNotification(String clientId, String title, String message);
  Stream<List<ClientNotification>> watchRecentNotifications(
    List<String> clientIds, {
    int limit = 5,
  });
  NotificationHistoryPager notificationHistory(List<String> clientIds);
  Future<int> notificationCount(List<String> clientIds);
}

abstract interface class AdminRepository
    implements
        AuthRepository,
        ClientRepository,
        PaymentRepository,
        MessageRepository {
  BikeRepository get bikes;
}
