import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/roommate_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'chat_detail_view.dart';

class RoommateBoardView extends StatelessWidget {
  RoommateBoardView({super.key});

  final RoommateController controller = Get.put(RoommateController());

  void _showPostBottomSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final availableTags = [
      'Early riser',
      'Night owl',
      'Non-smoker',
      'Quiet study',
    ];

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Post roommate profile',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller.areaController,
                decoration: const InputDecoration(
                  hintText: 'Preferred area (e.g., Near FAST)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller.budgetController,
                decoration: const InputDecoration(
                  hintText: 'Monthly budget (e.g., Rs 10k - 15k)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller.bioController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Short note about your routine...',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Lifestyle habits',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  children: availableTags.map((tag) {
                    final selected = controller.selectedPostTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: selected,
                      selectedColor: AppColors.primary.withValues(alpha: 0.2),
                      onSelected: (_) => controller.togglePostTag(tag),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.addMyProfile,
                  child: const Text('Publish profile'),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Roommate board'),
        actions: [
          TextButton.icon(
            onPressed: () => _showPostBottomSheet(context),
            icon: const Icon(Icons.add_rounded, color: AppColors.primary),
            label: const Text(
              'Post',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Horizontal Lifestyle Filter Chips
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: controller.filterTags.length,
              itemBuilder: (context, index) {
                final tag = controller.filterTags[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Obx(() {
                    final isSelected = controller.selectedTag.value == tag;
                    return ChoiceChip(
                      label: Text(tag),
                      selected: isSelected,
                      selectedColor: AppColors.primary.withValues(alpha: 0.2),
                      onSelected: (_) => controller.selectedTag.value = tag,
                    );
                  }),
                );
              },
            ),
          ),

          // 2. Roommate Cards List
          Expanded(
            child: Obx(() {
              final list = controller.filteredRoommates;
              if (list.isEmpty) {
                return Center(
                  child: Text(
                    'No roommates match this filter.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final person = list[index];
                  final List tags = person['tags'] ?? [];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface
                          : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row: Avatar + Name + Chat Button
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.15),
                              child: Text(
                                person['name'][0],
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    person['name'],
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    person['university'],
                                    style:
                                        Theme.of(context).textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () {
                                Get.to(
                                  () => ChatDetailView(
                                    ownerName: person['name'],
                                    hostelName: 'Roommate match',
                                  ),
                                );
                              },
                              child: const Text('Message'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Bio
                        Text(
                          person['bio'],
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),

                        // Budget & Area Metadata
                        Text(
                          '${person['budget']} · ${person['area']} · Move-in: ${person['moveIn']}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Lifestyle Tags
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: tags.map((t) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.lightSurfaceElevated,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                t.toString(),
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}