import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/owner/owner_dashboard_controller.dart';
import 'package:dormly/view/owner/owner_chat_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerChatScreen extends StatelessWidget {
  const OwnerChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OwnerDashboardController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
      ),
      child: SafeArea(
        child: Obx(() => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Chat",
                style: GoogleFonts.sora(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 18),
              if (controller.chats.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Center(
                    child: Text(
                      "No conversations yet",
                      style: GoogleFonts.dmSans(
                          fontSize: 15, color: theme.textTheme.bodyLarge?.color),
                    ),
                  ),
                )
              else
                ...controller.chats.map((chat) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => Get.to(() => OwnerChatDetailScreen(
                      name: chat['seekerName'] ?? chat['name'] ?? '',
                      hostel: chat['hostelName'] ?? '',
                      chatId: chat['id'] ?? '',
                    )),
                    child: _buildChatTile(context, chat, isDark),
                  ),
                )),
            ],
          ),
        )),
      ),
    );
  }

  Widget _buildChatTile(BuildContext context, dynamic chat, bool isDark) {
    final theme = Theme.of(context);
    final int unread = (chat['unreadCount'] ?? chat['unread'] ?? 0).toInt();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppTheme.primaryGradient),
            child: const Icon(Icons.person_outline_rounded, color: Color(0xFF0C1327), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      chat['seekerName'] ?? chat['name'] ?? '',
                      style: GoogleFonts.sora(fontSize: 15, fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface),
                    ),
                    Text(
                      chat['time'] ?? '',
                      style: GoogleFonts.dmSans(fontSize: 12, color: theme.textTheme.bodyLarge?.color),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        chat['lastMessage'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                          fontSize: 13.5,
                          color: unread > 0
                              ? theme.colorScheme.onSurface
                              : theme.textTheme.bodyLarge?.color,
                          fontWeight: unread > 0 ? FontWeight.w500 : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (unread > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "$unread",
                          style: GoogleFonts.dmSans(fontSize: 11.5, fontWeight: FontWeight.w700,
                              color: const Color(0xFF0C1327)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
