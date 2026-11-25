import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

@injectable
class NumericFormattingService {
  String formatDecimals({required double value}) {
    final formatter = NumberFormat();
    formatter.minimumFractionDigits = 0;
    formatter.maximumFractionDigits = 2;
    return formatter.format(value);
  }

  /// Formats the quantity to show as integer when decimal part is .0
  /// e.g., 100.0 becomes "100", 100.5 stays "100.5"
  String formatServingQuantity(double? quantity) {
    if (quantity == null) return '';
    final formatter = NumberFormat();
    if (quantity % 1 == 0) {
      formatter.minimumFractionDigits = 0;
      formatter.maximumFractionDigits = 0;
    } else {
      formatter.minimumFractionDigits = 0;
      formatter.maximumFractionDigits = 2;
    }
    return formatter.format(quantity);
  }
}
