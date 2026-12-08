import 'package:dormly/app/app_theme.dart';
import 'package:dormly/constant/app_route.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool isSeeker = true;
  String selectedGender = "Male";
  bool obscurePassword = true;

  final _nameController = TextEditingController();
  final _hostelNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _workplaceController = TextEditingController();
  final _cityController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _hostelNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _workplaceController.dispose();
    _cityController.dispose();
    super.dispose();
  }



  Widget _roleCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF38BDF8)
                  : (isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0)),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? (isDark ? Colors.white : const Color(0xFF0C1327))
                      : theme.textTheme.bodyLarge?.color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _genderPill(BuildContext context, String gender) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = selectedGender == gender;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedGender = gender;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF162544) : const Color(0xFFE0F2FE))
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF38BDF8)
                : (isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Text(
          gender,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? const Color(0xFF38BDF8)
                : theme.textTheme.bodyLarge?.color,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                        onPressed: () {
                          Get.back();
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      "Create account",
                      style: GoogleFonts.sora(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),
                FieldLabel(context, "I am a"),
                const SizedBox(height: 4),

                Row(
                  children: [
                    _roleCard(
                      context: context,
                      title: "Seeker",
                      subtitle: "Find a hostel",
                      isSelected: isSeeker,
                      onTap: () {
                        setState(() {
                          isSeeker = true;
                        });
                      },
                    ),

                    const SizedBox(width: 12),
                    _roleCard(
                      context: context,
                      title: "Owner",
                      subtitle: "List a hostel",
                      isSelected: !isSeeker,
                      onTap: () {
                        setState(() {
                          isSeeker = false;
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                if (isSeeker) ...[
                  FieldLabel(context, "Full name"),
                  TextField(
                    controller: _nameController,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "Ali Raza"),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "Phone"),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "+92 300 1234521"),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "Gender"),
                  Row(
                    children: [
                      _genderPill(context, "Male"),
                      const SizedBox(width: 12),
                      _genderPill(context, "Female"),
                    ],
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "Email"),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "ali@email.com"),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "Password"),
                  TextField(
                    controller: _passwordController,
                    obscureText: obscurePassword,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(
                      context,
                      "••••••••",
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off_outlined : Icons.remove_red_eye_outlined,
                          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "University or workplace (Optional)"),
                  TextField(
                    controller: _workplaceController,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "FAST University, Lahore"),
                  ),
                ] else ...[
                  FieldLabel(context, "Hostel name"),
                  TextField(
                    controller: _hostelNameController,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "Al-Madina Boys Hostel"),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "Owner name"),
                  TextField(
                    controller: _nameController,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "Muhammad Ali"),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "Email"),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "owner@hostel.com"),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "Phone"),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "+92 300 7654321"),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "City / Location"),
                  TextField(
                    controller: _cityController,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(context, "Lahore, Johar Town"),
                  ),
                  const SizedBox(height: 18),

                  FieldLabel(context, "Password"),
                  TextField(
                    controller: _passwordController,
                    obscureText: obscurePassword,
                    style: GoogleFonts.dmSans(color: theme.colorScheme.onSurface, fontSize: 15),
                    cursorColor: theme.colorScheme.primary,
                    decoration: CustomTextFieldDecoration.build(
                      context,
                      "••••••••",
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off_outlined : Icons.remove_red_eye_outlined,
                          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: AppTheme.primaryGradient,
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      if (_emailController.text.isEmpty || _passwordController.text.isEmpty ||
                          _nameController.text.isEmpty) {
                        Get.snackbar(
                          "Required",
                          "Please fill in all mandatory fields",
                          colorText: Colors.red,
                          snackPosition: SnackPosition.TOP,
                        );
                      } else {
                        AuthController.signup(
                          role: isSeeker ? 'seeker' : 'owner',
                          name: _nameController.text,
                          email: _emailController.text,
                          password: _passwordController.text,
                          hostelName: _hostelNameController.text,
                          phone: _phoneController.text,
                          gender: isSeeker ? selectedGender : '',
                          workplace: _workplaceController.text,
                          city: _cityController.text,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      isSeeker ? "Create account" : "Register Hostel",
                      style: GoogleFonts.dmSans(
                        color: isDark? Color(0xFF0C1327): Colors.white, // Dark navy text
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Already have an account? ",
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(AppRoute.loginRoute);
                        },
                        child: Text(
                          "Log in",
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}