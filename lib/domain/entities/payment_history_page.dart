import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';

class PaymentHistoryPage {
  final List<PaymentRecord> records;
  final PageCursor? cursor;
  final bool hasMore;

  const PaymentHistoryPage(
      {required this.records, this.cursor, this.hasMore = false});
}
