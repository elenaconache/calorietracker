import 'dart:async';
import 'package:calorietracker/shared/data/service/data_sync_service.dart';
import 'package:calorietracker/shared/data/service/date_change_service.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

@injectable
class AppLifecycleObserver extends WidgetsBindingObserver {
  final DataSyncService _dataSyncService;
  final DateChangeService _dateChangeService;

  Timer? _syncTimer;
  DateTime? _lastDate;

  AppLifecycleObserver({required DataSyncService dataSyncService, required DateChangeService dateChangeService})
    : _dataSyncService = dataSyncService,
      _dateChangeService = dateChangeService {
    _initializeForegroundSync();
  }

  void _initializeForegroundSync() {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Cancel timer when app goes to background
    if (state == AppLifecycleState.paused) {
      _syncTimer?.cancel();
    }
    // Start timer when app comes to foreground
    else if (state == AppLifecycleState.resumed) {
      _syncTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
        _dataSyncService.uploadLocalData();
      });
      _checkAndUpdateDate();
    }
  }

  void cancelTimer() {
    _syncTimer?.cancel();
  }

  void _checkAndUpdateDate() {
    final currentDate = DateTime.now();
    if (_lastDate == null || currentDate.day != _lastDate!.day || currentDate.month != _lastDate!.month || currentDate.year != _lastDate!.year) {
      _lastDate = currentDate;
      _dateChangeService.notifyDateChanged(currentDate);
    }
  }
}
