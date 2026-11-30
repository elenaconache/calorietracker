import 'dart:async';

import 'package:injectable/injectable.dart';

@lazySingleton
class DateChangeService {
  final StreamController<DateTime> _dateChangeController = StreamController<DateTime>.broadcast();

  Stream<DateTime> get dateChangeStream => _dateChangeController.stream;

  void notifyDateChanged(DateTime newDate) {
    _dateChangeController.add(newDate);
  }

  void dispose() {
    _dateChangeController.close();
  }
}
