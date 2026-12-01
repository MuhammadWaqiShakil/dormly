import 'package:get/get.dart';

class RequestTimelineController extends GetxController {
  // Index 2 = 'Visit scheduled' is the current active step
  var currentStepIndex = 2.obs;
  var visitSlotText = 'Sat, 6 Dec at 4:00 PM'.obs;

  final List timelineSteps = [
    {
      'title': 'Requested',
      'subtitle': 'Request sent for Double room',
      'time': '28 Nov, 10:15 AM',
    },
    {
      'title': 'Accepted',
      'subtitle': 'Mr. Rehman approved your request',
      'time': '28 Nov, 11:40 AM',
    },
    {
      'title': 'Visit scheduled',
      'subtitle': 'Inspection confirmed with owner',
      'time': 'Sat, 6 Dec at 4:00 PM',
    },
    {
      'title': 'Visited',
      'subtitle': 'Complete your on-site room check',
      'time': 'Pending',
    },
    {
      'title': 'Booked',
      'subtitle': 'Pay deposit & confirm bed allocation',
      'time': 'Pending',
    },
    {
      'title': 'Active stay',
      'subtitle': 'Move-in complete',
      'time': 'Pending',
    },
  ];

  void updateVisitSlot(String newSlot) {
    visitSlotText.value = newSlot;
  }

  void advanceStep() {
    if (currentStepIndex.value < timelineSteps.length - 1) {
      currentStepIndex.value++;
      final stepTitle = timelineSteps[currentStepIndex.value]['title'];
      Get.snackbar('Status updated', 'Request moved to: $stepTitle');
    }
  }
}