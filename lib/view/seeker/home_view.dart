import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/controller/location_controller.dart';
import 'hostel_map_view.dart';
import 'package:dormly/controller/seeker/explore_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/hostel_cards.dart';
import 'hostel_detail_view.dart';
import 'filters_view.dart';
import 'notifications_view.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  // Initialize the GetX controller
  final ExploreController controller = Get.put(ExploreController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Greeting & Notification Bell
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, ${(AuthController.currentUser.value?['name'] ?? 'there').toString().split(' ').first}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Obx(() => Text(
                        LocationController.to.position.value == null
                            ? 'Find your next hostel'
                            : 'Showing hostels nearest to you',
                        style: Theme.of(context).textTheme.bodyMedium,
                      )),
                    ],
                  ),
                  //Bell , Notification Icon
                  IconButton(
                    onPressed: () => Get.to(() => NotificationsView()),
                    icon: const Icon(Icons.notifications_none_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor:
                          isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      side: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Search Bar
              TextField(
                onChanged: controller.updateSearch,
                decoration: InputDecoration(
                  hintText: 'Search area or university',
                  prefixIcon: const Icon(Icons.search_rounded),
                  //filter button
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () => Get.to(() => FiltersView()),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Horizontal Filter Chips (Reactive with Obx)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = controller.filters[index];
                    return Obx(() {
                      final isSelected = controller.selectedFilter.value == filter;
                      return ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (_) => controller.changeFilter(filter),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary),
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      );
                    });
                  },
                ),
              ),
              const SizedBox(height: 22),

              // 4. Featured Section
              Text(
                'Featured',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Obx(() {
                final featured = controller.filteredHostels
                    .where((h) => h.isFeatured)
                    .toList();

                if (featured.isEmpty) {
                  return Text(
                    'No featured hostels match this filter.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  );
                }

                return Column(
                  children: featured
                      .map(
                        (hostel) => HostelCard(
                          hostel: hostel,
                          onTap: () => Get.to(() => HostelDetailView(hostel: hostel)),
                        ),
                      )
                      .toList(),
                );
              }),
              const SizedBox(height: 18),

              // 5. Nearby Section, sorted by distance from the device
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Near you',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton.icon(
                    onPressed: () => Get.to(() => HostelMapView(
                        hostels: controller.filteredHostels)),
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: const Text('Map'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(() {
                final nearby = LocationController.to
                    .nearestFirst(controller.filteredHostels);

                if (nearby.isEmpty) {
                  return Text(
                    'No hostels found.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  );
                }

                return Column(
                  children: nearby
                      .map(
                        (hostel) => HostelCard(
                          hostel: hostel,
                          onTap: () => Get.to(() => HostelDetailView(hostel: hostel)),
                        ),
                      )
                      .toList(),
                );
              }),
            ],
          ),
        ),
      ),

      
    );
  }
}