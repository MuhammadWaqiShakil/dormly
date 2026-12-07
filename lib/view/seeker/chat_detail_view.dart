
import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/chat_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatDetailView extends StatelessWidget {
  final String ownerName;
  final String hostelName;

  ChatDetailView({
    super.key,
    required this.ownerName,
    this.hostelName = 'Sunrise Hostel',
  });

  final ChatDetailController controller =
      Get.put(ChatDetailController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final surface = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;

    final border = isDark
        ? AppColors.darkBorder
        : AppColors.lightBorder;

    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: AppColors.primary.withValues(alpha: 0.13),
              child: Text(
                ownerName.isNotEmpty
                    ? ownerName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ownerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hostelName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final msg = controller.messages[index];
                  final bool isMe = msg['isMe'] as bool;

                  return Align(
                    alignment: isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth:
                            MediaQuery.of(context).size.width * 0.78,
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isMe ? AppColors.primary : surface,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(17),
                          topRight: const Radius.circular(17),
                          bottomLeft: Radius.circular(isMe ? 17 : 5),
                          bottomRight: Radius.circular(isMe ? 5 : 17),
                        ),
                        border: isMe
                            ? null
                            : Border.all(color: border),
                      ),
                      child: Text(
                        msg['text'] as String,
                        style: TextStyle(
                          color: isMe ? Colors.white : primaryText,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),

          Container(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            decoration: BoxDecoration(
              color: surface,
              border: Border(
                top: BorderSide(color: border),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'QUICK QUESTIONS',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: secondaryText,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.quickQuestions.length,
                    itemBuilder: (context, index) {
                      final question =
                          controller.quickQuestions[index];

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(
                            question,
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: AppColors.primary
                              .withValues(alpha: 0.09),
                          side: BorderSide(
                            color: AppColors.primary
                                .withValues(alpha: 0.20),
                          ),
                          onPressed: () {
                            controller.sendMessage(question);
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller.messageInput,
                            textCapitalization:
                                TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: 'Write a message...',
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.darkBg
                                  : AppColors.lightBg,
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 13,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(color: border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(color: border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            onSubmitted: (_) {
                              controller.sendMessage();
                            },
                          ),
                        ),
                        const SizedBox(width: 9),
                        Material(
                          color: AppColors.primary,
                          shape: const CircleBorder(),
                          child: IconButton(
                            onPressed: () {
                              controller.sendMessage();
                            },
                            icon: const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
