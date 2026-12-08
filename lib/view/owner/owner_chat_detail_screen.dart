import 'package:dormly/controller/auto_refresh.dart';
import 'dart:async';
import 'dart:convert';
import 'package:dormly/app/app_theme.dart';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class OwnerChatDetailScreen extends StatefulWidget {
  final String name;
  final String hostel;
  final String chatId;

  const OwnerChatDetailScreen({
    super.key,
    required this.name,
    required this.hostel,
    this.chatId = '',
  });

  @override
  State<OwnerChatDetailScreen> createState() => _OwnerChatDetailScreenState();
}

class _OwnerChatDetailScreenState extends State<OwnerChatDetailScreen> {
  final _messageController = TextEditingController();
  List<Map<String, dynamic>> messages = [];
  Timer? _timer;
  int _sending = 0;

  @override
  void initState() {
    super.initState();
    if (widget.chatId.isNotEmpty) {
      _fetchMessages();
      _timer = Timer.periodic(AutoRefresh.interval, (_) => _fetchMessages());
    }
  }

  Future<void> _fetchMessages() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.chats}/${widget.chatId}/messages'),
      );
      if (response.statusCode == 200 && mounted && _sending == 0) {
        final List data = jsonDecode(response.body);
        final userId = AuthController.currentUser.value?['id'];
        setState(() {
          messages = data.map<Map<String, dynamic>>((m) => {
            'text': m['text'] ?? '',
            'isMe': m['senderId'] == userId,
          }).toList();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer?.cancel();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({"text": text, "isMe": true});
    });
    _messageController.clear();

    if (widget.chatId.isEmpty) return;
    final user = AuthController.currentUser.value;
    _sending++;
    try {
      await http.post(
        Uri.parse('${ApiConstants.chats}/${widget.chatId}/messages'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'senderRole': 'owner',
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_ios_new, size: 18,
                            color: theme.colorScheme.onSurface),
                        onPressed: () => Get.back(),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name,
                            style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurface),
                          ),
                          Text(
                            widget.hostel,
                            style: GoogleFonts.dmSans(fontSize: 12.5,
                                color: theme.textTheme.bodyLarge?.color),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg["isMe"] as bool;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                        decoration: BoxDecoration(
                          gradient: isMe ? AppTheme.primaryGradient : null,
                          color: isMe ? null : theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: isMe ? null : Border.all(
                            color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(
                          msg["text"],
                          style: GoogleFonts.dmSans(
                            fontSize: 14.5,
                            fontWeight: isMe ? FontWeight.w500 : FontWeight.w400,
                            color: isMe ? const Color(0xFF0C1327) : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                        cursorColor: theme.colorScheme.primary,
                        decoration: CustomTextFieldDecoration.build(context, "Type a message..."),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send_rounded, color: Color(0xFF0C1327), size: 22),
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
