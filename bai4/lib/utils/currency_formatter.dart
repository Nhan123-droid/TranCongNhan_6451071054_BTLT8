import 'package:intl/intl.dart';

final NumberFormat _currencyFormatter = NumberFormat.decimalPattern('vi_VN');

String formatVnd(double value) {
  return '${_currencyFormatter.format(value.round())} VND';
}
