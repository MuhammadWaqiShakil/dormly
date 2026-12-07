
import 'package:dormly/constant/app_colors.dart';
import 'package:dormly/controller/seeker/filter_controller.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FiltersView extends StatelessWidget {
  FiltersView({super.key});

  final FilterController controller = Get.put(FilterController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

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
      body: Obx(
        () => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Find your ideal hostel',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Adjust your preferences to narrow down your search.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 22),

              // Monthly budget
              _buildSectionCard(
                context,
                surfaceColor,
                borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(context, 'Monthly budget'),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your price range',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          'Rs ${controller.priceRange.value.start.round()} - ${controller.priceRange.value.end.round()}',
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
                      inactiveColor: AppColors.primary.withValues(alpha: 0.15),
                      labels: RangeLabels(
                        'Rs ${controller.priceRange.value.start.round()}',
                        'Rs ${controller.priceRange.value.end.round()}',
                      ),
                      onChanged: (values) {
                        controller.priceRange.value = values;
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Rs 5,000', style: theme.textTheme.labelSmall),
                        Text('Rs 40,000+', style: theme.textTheme.labelSmall),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Gender
              _buildSectionCard(
                context,
                surfaceColor,
                borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(context, 'Hostel preference'),
                    const SizedBox(height: 12),
                    _buildChoiceChips(
                      controller.genderOptions,
                      controller.selectedGender.value,
                      (value) => controller.selectedGender.value = value,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Room type
              _buildSectionCard(
                context,
                surfaceColor,
                borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(context, 'Room type'),
                    const SizedBox(height: 12),
                    _buildChoiceChips(
                      controller.roomTypeOptions,
                      controller.selectedRoomType.value,
                      (value) => controller.selectedRoomType.value = value,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Facilities
              _buildSectionCard(
                context,
                surfaceColor,
                borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(context, 'Facilities'),
                    const SizedBox(height: 5),
                    Text(
                      'Select the facilities you need.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: controller.facilityOptions.map((facility) {
                        final selected =
                            controller.selectedFacilities.contains(facility);

                        return FilterChip(
                          label: Text(facility),
                          selected: selected,
                          showCheckmark: false,
                          avatar: Icon(
                            selected
                                ? Icons.check_circle_rounded
                                : Icons.add_circle_outline_rounded,
                            size: 17,
                            color: selected
                                ? AppColors.primary
                                : theme.iconTheme.color,
                          ),
                          selectedColor:
                              AppColors.primary.withValues(alpha: 0.14),
                          backgroundColor: isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated,
                          side: BorderSide(
                            color: selected
                                ? AppColors.primary
                                : borderColor,
                          ),
                          labelStyle: TextStyle(
                            color: selected
                                ? AppColors.primary
                                : theme.textTheme.bodyMedium?.color,
                            fontWeight: FontWeight.w500,
                          ),
                          onSelected: (_) {
                            controller.toggleFacility(facility);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Minimum rating
              _buildSectionCard(
                context,
                surfaceColor,
                borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(context, 'Minimum rating'),
                    const SizedBox(height: 12),
                    _buildChoiceChips(
                      controller.ratingOptions.map((rating) {
                        return rating == 0.0 ? 'Any' : '${rating}+ stars';
                      }).toList(),
                      controller.minRating.value == 0.0
                          ? 'Any'
                          : '${controller.minRating.value}+ stars',
                      (value) {
                        final index = controller.ratingOptions.indexWhere(
                          (rating) => rating == 0.0
                              ? value == 'Any'
                              : value == '${rating}+ stars',
                        );

                        if (index != -1) {
                          controller.minRating.value =
                              controller.ratingOptions[index];
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Maximum distance
              _buildSectionCard(
                context,
                surfaceColor,
                borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: FieldLabel(
                            context,
                            'Distance from university',
                          ),
                        ),
                        Text(
                          '${controller.maxDistance.value.toStringAsFixed(1)} km',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: controller.maxDistance.value,
                      min: 0.5,
                      max: 15,
                      divisions: 29,
                      activeColor: AppColors.primary,
                      inactiveColor:
                          AppColors.primary.withValues(alpha: 0.15),
                      onChanged: (value) {
                        controller.maxDistance.value = value;
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('0.5 km', style: theme.textTheme.labelSmall),
                        Text('15 km', style: theme.textTheme.labelSmall),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // Fixed bottom action
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceColor,
          border: Border(
            top: BorderSide(color: borderColor),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: controller.applyFilters,
              child: const Text('Apply filters'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    Color surfaceColor,
    Color borderColor, {
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }

  Widget _buildChoiceChips(
    List<String> options,
    String selectedValue,
    ValueChanged<String> onSelected,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final selected = selectedValue == option;

        return ChoiceChip(
          label: Text(option),
          selected: selected,
          showCheckmark: false,
          selectedColor: AppColors.primary.withValues(alpha: 0.15),
          side: BorderSide(
            color: selected
                ? AppColors.primary
                : Colors.grey.withValues(alpha: 0.3),
          ),
          labelStyle: TextStyle(
            color: selected ? AppColors.primary : null,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
          onSelected: (_) => onSelected(option),
        );
      }).toList(),
    );
  }
}
