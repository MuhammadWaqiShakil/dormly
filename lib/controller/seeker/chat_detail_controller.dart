import 'package:dormly/controller/auto_refresh.dart';
import 'dart:convert';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ChatDetailController extends GetxController with AutoRefresh {
  @override
  Future<void> refreshData() => fetchMessages(silent: true);

  final TextEditingController messageInput = TextEditingController();
  var messages = <dynamic>[].obs;
  var isLoading = false.obs;

  final List<String> quickQuestions = [
    'Is the room available?',
    'Can I visit tomorrow?',
  ];

  String? _chatId;
  int _sending = 0;

  void init(String chatId) {
    _chatId = chatId;
    fetchMessages();
  }

  Future<void> fetchMessages({bool silent = false}) async {
    if (_chatId == null) return;
    if (!silent) isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('${ApiConstants.chats}/$_chatId/messages'));
      if (response.statusCode == 200 && _sending == 0) {
        final List data = jsonDecode(response.body);
        final userId = AuthController.currentUser.value?['id'];
        messages.value = data.map((m) => {
          'text': m['text'] ?? '',
          'isMe': m['senderId'] == userId,
        }).toList();
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendMessage([String? quickText]) async {
    final text = (quickText ?? messageInput.text).trim();
    if (text.isEmpty) return;

    final user = AuthController.currentUser.value;
    messages.add({'text': text, 'isMe': true});
    if (quickText == null) messageInput.clear();

    if (_chatId == null) return;
    _sending++;
    try {
      await http.post(
        Uri.parse('${ApiConstants.chats}/$_chatId/messages'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'senderRole': user?['role'] ?? 'seeker',
          'senderId': user?['id'] ?? '',
          'text': text,
        }),
      );
    } catch (_) {
    } finally {
      _sending--;
    }
  }

  @override
  void onClose() {
    messageInput.dispose();
    super.onClose();
  }
}
