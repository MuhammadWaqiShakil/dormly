import 'package:dormly/model/chat_model.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  var conversations = <ChatModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadDummyChats();
  }

  void loadDummyChats() {
    conversations.value = [
      ChatModel(
        senderName: 'Mr. Rehman',
        lastMessage: 'Saturday works for the visit.',
        unreadCount: 2,
      ),
      ChatModel(
        senderName: 'Cedar House',
        lastMessage: 'Room is available from 5 Dec.',
        unreadCount: 0,
      ),
      ChatModel(
        senderName: 'Ms. Farah',
        lastMessage: 'Please share your CNIC copy.',
        unreadCount: 0,
      ),
    ];
  }
}