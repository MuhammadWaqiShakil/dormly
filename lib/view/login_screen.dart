import 'package:dormly/view/forgot_password_screen.dart';
import 'package:dormly/app/app_theme.dart';
import 'package:dormly/constant/app_route.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/controller/theme_controller.dart';

import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final ThemeController themeController = Get.put(ThemeController());

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: AppTheme.primaryGradient, // Gradient from AppTheme
                            ),
                            child: const Icon(
                              Icons.home_outlined,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          Obx(() {
                            return Switch(
                              value: themeController.isDarkMode.value,
                              hoverColor: Colors.white,
                              onChanged: (value) {
                                themeController.toggleTheme();
                              },
                            );
                          }),
                        ],
                      ),


                      const SizedBox(height: 24),

                      Text(
                        "Welcome back",
                        style: theme.textTheme.headlineLarge,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Log in to find or manage hostels.",
                        style: theme.textTheme.bodyLarge,
                      ),

                      const SizedBox(height: 28),

                      // --- Email Field ---
                      FieldLabel(context, "Email"),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: GoogleFonts.dmSans(
                          color: theme.colorScheme.onSurface,
                          fontSize: 15,
                        ),
                        cursorColor: theme.colorScheme.primary,
                        decoration: CustomTextFieldDecoration.build(context, "ali@email.com")
                      ),

                      const SizedBox(height: 18),
                      
                      FieldLabel(context, "Password"),
                      const SizedBox(height: 8),
                      Obx(() {
                        return TextField(
                          controller: _passwordController,
                          obscureText: AuthController.obscurePassword.value,
                          style: GoogleFonts.dmSans(
                            color: theme.colorScheme.onSurface,
                            fontSize: 15,
                          ),
                          cursorColor: theme.colorScheme.primary,
                          decoration:   CustomTextFieldDecoration.build(
                            context,
                            "••••••••",
                            suffixIcon: IconButton(
                              onPressed: AuthController.changeObscure,
                              icon: Icon(
                                AuthController.obscurePassword.value
                                    ? Icons.visibility_off_outlined
                                    : Icons.remove_red_eye_outlined,
                                color: isDark
                                    ? const Color(0xFF64748B)
                                    : const Color(0xFF94A3B8),
                                size: 20,
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 12),


                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () => Get.to(() => const ForgotPasswordScreen()),
                          child: Text(
                            "Forgot password?",
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? const Color(0xFF8190B7)
                                  : theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Container(
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            if (_emailController.text.isEmpty ||
                                _passwordController.text.isEmpty) {
                              Get.snackbar(
                                "Error",
                                "Email and Password are required",
                                colorText: Colors.red,
                                snackPosition: SnackPosition.TOP,
                              );
                            } else {
                              AuthController.login(
                                email: _emailController.text,
                                password: _passwordController.text,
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
                          child: Obx(() {
                            if (AuthController.isLoading.value) {
                              return const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Color(0xFF0C1327),
                                ),
                              );
                            }
                            return Text(
                              "Continue",
                              style: GoogleFonts.dmSans(
                                color: isDark? Color(0xFF0C1327): Color(0xFFFFFFFF),
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            );
                          }),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Center(
                        child: GestureDetector(
                          onTap: () {
                            AuthController.login(
                              email: 'admin@dormly.com',
                              password: 'admin123',
                            );
                          },
                          child: Text(
                            "Sign in as Admin",
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? const Color(0xFF64748B)
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),

                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "New here? ",
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.toNamed(AppRoute.signupRoute);
                              },
                              child: Text(
                                "Create account",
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
            ],
          ),
        ),
      ),
    );
  }
}