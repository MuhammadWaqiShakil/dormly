import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/chat_controller.dart';
import 'chat_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MessagesView extends StatelessWidget {
  MessagesView({super.key});

  final ChatController controller = Get.put(ChatController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.conversations.isEmpty) {
          return Center(
            child: Text('No messages yet.', style: Theme.of(context).textTheme.bodyMedium),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.conversations.length,
          itemBuilder: (context, index) {
            final chat = controller.conversations[index];
            final String name = _name(chat);
            final String lastMsg = _lastMessage(chat);
            final int unread = _unread(chat);
            final String chatId = _id(chat);

            return GestureDetector(
              onTap: () => Get.to(() => ChatDetailView(
                    ownerName: name,
                    hostelName: _hostel(chat),
                    chatId: chatId,
                  )),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      child: Text(
                        name.isNotEmpty ? name[0] : '?',
                        style: const TextStyle(
                            color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(lastMsg,
                              style: Theme.of(context).textTheme.bodyMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (unread > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                            color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                        child: Text('$unread',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                      )
                    else
                      Icon(Icons.chevron_right_rounded,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  String _name(dynamic chat) {
    if (chat is Map) {
      final myId = AuthController.currentUser.value?['id'];
      final other = chat['ownerId'] == myId ? chat['seekerName'] : chat['ownerName'];
      return other ?? chat['name'] ?? '';
    }
    return chat.senderName ?? '';
  }

  String _lastMessage(dynamic chat) {
    if (chat is Map) return chat['lastMessage'] ?? '';
    return chat.lastMessage ?? '';
  }

  int _unread(dynamic chat) {
    if (chat is Map) return (chat['unreadCount'] ?? chat['unread'] ?? 0).toInt();
    return chat.unreadCount ?? 0;
  }

  String _id(dynamic chat) {
    if (chat is Map) return chat['id'] ?? '';
    return '';
  }

  String _hostel(dynamic chat) {
    if (chat is Map) return chat['hostelName'] ?? '';
    return '';
  }
}
