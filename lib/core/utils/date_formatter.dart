import 'package:intl/intl.dart';

class DateFormatter {
  static final _date = DateFormat('dd MMM yyyy', 'id_ID');
  static final _dateTime = DateFormat('dd MMM yyyy HH:mm', 'id_ID');
  static final _key = DateFormat('yyyyMMdd');

  static String date(DateTime value) => _date.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value);
  static String invoiceKey(DateTime value) => _key.format(value);
}
