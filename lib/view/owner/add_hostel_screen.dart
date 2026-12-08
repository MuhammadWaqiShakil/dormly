import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/owner/add_hostel_controller.dart';
import 'package:dormly/view/widgets/owner/add_hostel_screen/build_step1_basics.dart';
import 'package:dormly/view/widgets/owner/add_hostel_screen/build_step2_location.dart';
import 'package:dormly/view/widgets/owner/add_hostel_screen/build_step3_photos.dart';
import 'package:dormly/view/widgets/owner/add_hostel_screen/build_step4_rooms.dart';
import 'package:dormly/view/widgets/owner/add_hostel_screen/build_step5_facilities.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/owner/add_hostel_screen/build_step6_review.dart';

class AddHostelScreen extends GetView<AddHostelController> {
  const AddHostelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AddHostelController());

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
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopBar(context),
                      const SizedBox(height: 20),
                      Obx(() {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: controller.currentStep.value / 6,
                            minHeight: 4,
                            backgroundColor: isDark
                                ? const Color(0xFF1E283F)
                                : const Color(0xFFE2E8F0),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF38BDF8),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 14),
                      Obx(() {
                        return Text(
                          "Step ${controller.currentStep.value} of 6 · ${controller.stepTitles[controller.currentStep.value - 1]}",
                          style: GoogleFonts.dmSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                      Obx(() {
                        return _buildCurrentStepView(context);
                      }),
                    ],
                  ),
                ),
              ),
              _buildBottomButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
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
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: theme.colorScheme.onSurface,
            ),
            onPressed: () => controller.prevStep(),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          "Add hostel",
          style: GoogleFonts.sora(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentStepView(BuildContext context) {
    switch (controller.currentStep.value) {
      case 1:
        return buildStep1Basics(context, controller);
      case 2:
        return buildStep2Location(context, controller);
      case 3:
        return buildStep3Photos(context);
      case 4:
        return buildStep4Rooms(context, controller);
      case 5:
        return buildStep5Facilities(context, controller);
      case 6:
        return buildStep6Review(context, controller);
      default:
        return buildStep1Basics(context, controller);
    }
  }

  Widget _buildBottomButtons(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: Obx(() {
        final step = controller.currentStep.value;
        return Row(
          children: [
            if (step > 1 && step < 6) ...[
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => controller.prevStep(),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: isDark
                          ? const Color(0xFF19203A)
                          : const Color(0xFFF1F5F9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF252F4B)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                    ),
                    child: Text(
                      "Back",
                      style: GoogleFonts.dmSans(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: AppTheme.primaryGradient,
                ),
                child: ElevatedButton(
                  onPressed: () => controller.nextStep(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    step == 6 ? "Submit for approval" : "Next",
                    style: GoogleFonts.dmSans(
                      color: const Color(0xFF0C1327),
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}