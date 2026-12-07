import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/explore_controller.dart';
import 'package:dormly/view/widgets/hostel_cards.dart';
import 'package:dormly/view/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'filters_view.dart';
import 'hostel_detail_view.dart';
import 'notifications_view.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final ExploreController controller = Get.put(ExploreController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting and notifications
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, Ali',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Lahore near FAST University',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () => Get.to(() => NotificationsView()),
                    icon: const Icon(Icons.notifications_none_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: isDark
                          ? AppColors.darkSurface
                          : AppColors.lightSurface,
                      side: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Search bar
              TextField(
                onChanged: controller.updateSearch,
                decoration: InputDecoration(
                  hintText: 'Search hostel, area or university',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: 'Filters',
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () => Get.to(() => FiltersView()),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Quick filters
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.filters.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = controller.filters[index];

                    return Obx(() {
                      final isSelected =
                          controller.selectedFilter.value == filter;

                      return ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (_) =>
                            controller.changeFilter(filter),
                        selectedColor: AppColors.primary,
                        backgroundColor: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                        ),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : theme.textTheme.bodyMedium?.color,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                        showCheckmark: false,
                      );
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Featured hostels
              const SectionHeader(title: 'Featured hostels'),
              const SizedBox(height: 12),

              Obx(() {
                final featured = controller.filteredHostels
                    .where((hostel) => hostel.isFeatured)
                    .toList();

                if (featured.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No featured hostels match your search.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  );
                }

                return Column(
                  children: featured.map((hostel) {
                    return HostelCard(
                      hostel: hostel,
                      onTap: () => Get.to(
                        () => HostelDetailView(hostel: hostel),
                      ),
                    );
                  }).toList(),
                );
              }),

              const SizedBox(height: 12),

              // Nearby hostels (excluding featured listings)
              const SectionHeader(title: 'More hostels nearby'),
              const SizedBox(height: 12),

              Obx(() {
                final nearby = controller.filteredHostels
                    .where((hostel) => !hostel.isFeatured)
                    .toList();

                if (nearby.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No more hostels found. Try another search or filter.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  );
                }

                return Column(
                  children: nearby.map((hostel) {
                    return HostelCard(
                      hostel: hostel,
                      onTap: () => Get.to(
                        () => HostelDetailView(hostel: hostel),
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}