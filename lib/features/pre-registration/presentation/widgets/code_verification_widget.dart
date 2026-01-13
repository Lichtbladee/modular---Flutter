import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_theme.dart';

class CodeVerificationWidget extends StatelessWidget {
  final TextEditingController codeController;
  final VoidCallback onConfirm;
  final VoidCallback onResend;
  final VoidCallback onSkip;

  const CodeVerificationWidget({
    super.key,
    required this.codeController,
    required this.onConfirm,
    required this.onResend,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: codeController,
          maxLength: 6,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: "Enter Verification Code",
            counterText: "",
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

        // ✅ Confirm button
        ElevatedButton(
          onPressed: onConfirm,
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
          child: const Text("Confirm"),
        ),
        const SizedBox(height: 12),

        // ✅ Resend + Skip
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: onResend,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.linkedInBlue,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
              child: const Text("Resend Code"),
            ),
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.linkedInGray,
                textStyle: const TextStyle(fontWeight: FontWeight.w500),
              ),
              child: const Text("Skip for now"),
            ),
          ],
        ),
      ],
    );
  }
}
