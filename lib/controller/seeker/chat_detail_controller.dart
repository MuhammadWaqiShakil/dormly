import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatDetailController extends GetxController {
  final TextEditingController messageInput = TextEditingController();

  // Reactive list of chat messages
var messages = <dynamic>[].obs;

  final List<String> quickQuestions = [
    'Is the room available?',
    'Can I visit tomorrow?',
  ];

  @override
  void onInit() {
    super.onInit();
    loadDummyMessages();
  }

  void loadDummyMessages() {
    messages.value = [
      {
        'text': 'Hello! Double rooms are available from 1 December.',
        'isMe': false,
      },
      {
        'text': 'Great. Can I visit on Saturday at 4?',
        'isMe': true,
      },
      {
        'text': 'Saturday works. I will confirm in your request.',
        'isMe': false,
      },
    ];
  }

  void sendMessage([String? quickText]) {
    final text = (quickText ?? messageInput.text).trim();
    if (text.isEmpty) return;

    messages.add({
      'text': text,
      'isMe': true,
    });

    if (quickText == null) {
      messageInput.clear();
    }
  }

  @override
  void onClose() {
    messageInput.dispose();
    super.onClose();
  }
}