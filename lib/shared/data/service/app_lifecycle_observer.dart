import 'dart:async';
import 'package:calorietracker/shared/data/service/data_sync_service.dart';
import 'package:material_ui/material_ui.dart';

class AppLifecycleObserver extends WidgetsBindingObserver {
  final DataSyncService dataSyncService;
  Timer? _syncTimer;

  AppLifecycleObserver({required this.dataSyncService});

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Cancel timer when app goes to background
    if (state == AppLifecycleState.paused) {
      _syncTimer?.cancel();
    }
    // Start timer when app comes to foreground
    else if (state == AppLifecycleState.resumed) {
      _syncTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
        dataSyncService.uploadLocalData();
      });
    }
  }

  void cancelTimer() {
    _syncTimer?.cancel();
  }
}
