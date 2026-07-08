import '../../core/utils/invoice_number_generator.dart';
import '../repositories/setting_repository.dart';

class InvoiceService {
  final _settings = SettingRepository();

  Future<String> nextInvoiceNumber() async {
    final prefix = await _settings.get('invoice_prefix', fallback: 'INV');
    return InvoiceNumberGenerator.generate(prefix: prefix);
  }
}
