import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/filter_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FiltersView extends StatelessWidget {
  FiltersView({super.key});

  final FilterController controller = Get.put(FilterController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filters'),
        actions: [
          TextButton(
            onPressed: controller.resetFilters,
            child: const Text(
              'Reset',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Monthly Rent Range
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Monthly budget',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    'Rs ${controller.priceRange.value.start.round()} - Rs ${controller.priceRange.value.end.round()}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              RangeSlider(
                values: controller.priceRange.value,
                min: 5000,
                max: 40000,
                divisions: 35,
                activeColor: AppColors.primary,
                onChanged: (values) => controller.priceRange.value = values,
              ),
              const SizedBox(height: 16),

              // 2. Gender Type
              Text(
                'Gender',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: controller.genderOptions.map((gender) {
                  final isSelected = controller.selectedGender.value == gender;
                  return ChoiceChip(
                    label: Text(gender),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    onSelected: (_) => controller.selectedGender.value = gender,
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // 3. Room Type
              Text(
                'Room type',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: controller.roomTypeOptions.map((room) {
                  final isSelected = controller.selectedRoomType.value == room;
                  return ChoiceChip(
                    label: Text(room),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    onSelected: (_) => controller.selectedRoomType.value = room,
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // 4. Facilities Multi-Select
              Text(
                'Facilities',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.facilityOptions.map((facility) {
                  final isSelected =
                      controller.selectedFacilities.contains(facility);
                  return FilterChip(
                    label: Text(facility),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    onSelected: (_) => controller.toggleFacility(facility),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // 5. Minimum Rating
              Text(
                'Minimum rating',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: controller.ratingOptions.map((rating) {
                  final label = rating == 0.0 ? 'Any' : '★ ${rating}+';
                  final isSelected = controller.minRating.value == rating;
                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    onSelected: (_) => controller.minRating.value = rating,
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // 6. Max Distance from University
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Max distance from you',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    controller.maxDistance.value >= FilterController.anyDistance
                        ? 'Any'
                        : '${controller.maxDistance.value.toStringAsFixed(1)} km',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Slider(
                value: controller.maxDistance.value,
                min: 0.5,
                max: 15.0,
                divisions: 29,
                activeColor: AppColors.primary,
                onChanged: (val) => controller.maxDistance.value = val,
              ),
            ],
          ),
        ),
      ),

      // Bottom Apply Button
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: controller.applyFilters,
            child: const Text('Apply filters'),
          ),
        ),
      ),
    );
  }
}