import 'package:get/get.dart';

class NotificationController extends GetxController {
  var notifications = [].obs;

  @override
  void onInit() {
    super.onInit();
    loadDummyNotifications();
  }

  void loadDummyNotifications() {
    notifications.value = [
      {
        'title': 'Request accepted',
        'subtitle': 'Mr. Rehman accepted your request for Sunrise Hostel.',
        'time': '10m ago',
        'type': 'request',
        'isRead': false,
      },
      {
        'title': 'Visit reminder',
        'subtitle': 'Scheduled visit at Sunrise Hostel tomorrow at 4:00 PM.',
        'time': '2h ago',
        'type': 'visit',
        'isRead': false,
      },
      {
        'title': 'New message',
        'subtitle': 'Cedar House: Room is available from 5 Dec.',
        'time': 'Yesterday',
        'type': 'message',
        'isRead': true,
      },
      {
        'title': 'New match near FAST',
        'subtitle': 'Al-Noor Boys Hostel (Rs 13,500/mo) matches your budget.',
        'time': '2d ago',
        'type': 'match',
        'isRead': true,
      },
    ];
  }

  void markAsRead(int index) {
    final item = Map.from(notifications[index]);
    item['isRead'] = true;
    notifications[index] = item;
  }

  void markAllAsRead() {
    notifications.value = notifications.map((item) {
      final updated = Map.from(item);
      updated['isRead'] = true;
      return updated;
    }).toList();
  }
}