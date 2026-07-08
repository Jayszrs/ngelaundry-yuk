import '../../backend/repositories/order_repository.dart';
import 'date_formatter.dart';

class InvoiceNumberGenerator {
  static Future<String> generate({String prefix = 'INV'}) async {
    final now = DateTime.now();
    final key = DateFormatter.invoiceKey(now);
    final count = await OrderRepository().countOrdersForDate(now);
    final sequence = (count + 1).toString().padLeft(4, '0');
    return '$prefix-$key-$sequence';
  }
}
