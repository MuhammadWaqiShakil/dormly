import 'dart:async';
import 'package:get/get.dart';

/// Re-fetches from the server while the controller is alive, so changes made
/// by other users show up without logging in again.
mixin AutoRefresh on GetxController {
  static const interval = Duration(seconds: 3);

  Timer? _timer;
  bool _busy = false;

  Future<void> refreshData();

  @override
  void onInit() {
    super.onInit();
    _timer = Timer.periodic(interval, (_) async {
      if (_busy) return;
      _busy = true;
      try {
        await refreshData();
      } finally {
        _busy = false;
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
