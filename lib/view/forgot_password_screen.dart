import 'package:dormly/app/app_theme.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/view/widgets/field_label.dart';
import 'package:dormly/view/widgets/shared/custom_textfield.dart';
import 'package:dormly/view/widgets/shared/screen_parts.dart';
import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildTopBar(context, "Reset password"),
                const SizedBox(height: 20),
                Text(
                  "Enter the email and phone number on your account.",
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                FieldLabel(context, "Email"),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration:
                      CustomTextFieldDecoration.build(context, "ali@email.com"),
                ),
                const SizedBox(height: 18),
                FieldLabel(context, "Phone"),
                const SizedBox(height: 8),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: CustomTextFieldDecoration.build(
                      context, "+92 300 1234521"),
                ),
                const SizedBox(height: 18),
                FieldLabel(context, "New password"),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration:
                      CustomTextFieldDecoration.build(context, "••••••••"),
                ),
                const SizedBox(height: 28),
                buildGradientButton("Change password", () {
                  AuthController.resetPassword(
                    email: _emailController.text,
                    phone: _phoneController.text,
                    password: _passwordController.text,
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
