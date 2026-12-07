
import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/send_request_controller.dart';
import 'package:dormly/model/hostel_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SendRequestView extends StatelessWidget {
  final HostelModel hostel;

  SendRequestView({super.key, required this.hostel});

  final SendRequestController controller = Get.put(
    SendRequestController(),
  );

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send request'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            Row(
              children: [
                _buildStep('1', 'Room'),
                _buildStepLine(),
                _buildStep('2', 'Date'),
                _buildStepLine(),
                _buildStep('3', 'Message'),
              ],
            ),

            const SizedBox(height: 24),

            // Hostel summary
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.apartment_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hostel.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hostel.area,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (hostel.isVerified)
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.primary,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            // Room selection
            Text(
              'Choose your room',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Select the room you want to request.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 14),

            ...controller.roomOptions.asMap().entries.map((entry) {
              final index = entry.key;
              final room = entry.value;

              return Obx(() {
                final selected =
                    controller.selectedRoomIndex.value == index;

                return GestureDetector(
                  onTap: () => controller.selectRoom(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : border,
                        width: selected ? 1.7 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.bed_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                room['title'],
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                room['bedsLeft'],
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                room['deposit'],
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Rs ${room['price']}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: selected
                                    ? AppColors.primary
                                    : null,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Icon(
                              selected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.secTxt,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              });
            }),

            const SizedBox(height: 16),

            // Move-in date
            Text(
              'Preferred move-in date',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'When would you like to move in?',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),

            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => controller.pickMoveInDate(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Obx(
                        () => Text(
                          controller.moveInDate.value,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 26),

            // Message
            Text(
              'Message to the owner',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Introduce yourself or ask about the room.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),

            TextField(
              controller: controller.messageController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Write a message to the owner...',
                alignLabelWithHint: true,
                filled: true,
                fillColor: surface,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Quick messages',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.quickMessages.map((message) {
                return ActionChip(
                  label: Text(message),
                  avatar: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 15,
                  ),
                  onPressed: () => controller.setQuickMessage(message),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Request summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Request summary',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _summaryRow(
                      context,
                      'Hostel',
                      hostel.name,
                    ),
                    const SizedBox(height: 10),
                    _summaryRow(
                      context,
                      'Room',
                      controller.selectedRoom['type'],
                    ),
                    const SizedBox(height: 10),
                    _summaryRow(
                      context,
                      'Move-in',
                      controller.moveInDate.value,
                    ),
                    const Divider(height: 24),
                    _summaryRow(
                      context,
                      'Monthly rent',
                      'Rs ${controller.selectedRoom['price']}',
                      isBold: true,
                    ),
                    const SizedBox(height: 10),
                    _summaryRow(
                      context,
                      'Request validity',
                      '48 hours',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Reminder
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primary,
                    size: 19,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Sending a request does not guarantee a booking. Wait for the owner to respond before making arrangements.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Bottom action bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: surface,
          border: Border(
            top: BorderSide(color: border),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Obx(
                () => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly rent',
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(
                      'Rs ${controller.selectedRoom['price']}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => controller.submitRequest(hostel.name),
                  icon: const Icon(Icons.send_rounded, size: 17),
                  label: const Text('Send request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String number, String label) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary),
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine() {
    return Container(
      width: 25,
      height: 1.5,
      margin: const EdgeInsets.only(bottom: 20),
      color: AppColors.primary.withValues(alpha: 0.4),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    String label,
    String value, {
    bool isBold = false,
  }) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: style,
          ),
        ),
      ],
    );
  }
}
