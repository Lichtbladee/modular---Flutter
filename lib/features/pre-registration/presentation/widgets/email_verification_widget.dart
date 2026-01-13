import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_theme.dart';

class EmailVerificationWidget extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSendCode;

  const EmailVerificationWidget({
    super.key,
    required this.controller,
    required this.onSendCode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: "Email Address",
            labelStyle: TextStyle(color: AppTheme.linkedInGray),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppTheme.linkedInBlue, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: onSendCode,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.linkedInBlue,
            foregroundColor: AppTheme.linkedInWhite,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text("Send Verification Code"),
        ),
      ],
    );
  }
}
