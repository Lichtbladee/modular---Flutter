import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../home/presentation/widgets/email_verification_popup.dart';

class EmailVerificationBanner extends ConsumerWidget {
  const EmailVerificationBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    // Don't show banner if user is null or email is already verified
    if (user == null || user.isEmailVerified) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.orange[100],
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange[800],
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Please verify your email address',
              style: TextStyle(
                color: Colors.orange[800],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () => _showVerificationPopup(context, ref),
            style: TextButton.styleFrom(
              foregroundColor: Colors.orange[800],
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
            child: const Text(
              'Verify Now',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: () => _dismissBanner(ref),
            icon: Icon(
              Icons.close,
              color: Colors.orange[800],
              size: 18,
            ),
            constraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  void _showVerificationPopup(BuildContext context, WidgetRef ref) {
    final authNotifier = ref.read(authProvider.notifier);
    final user = ref.read(authProvider).user;

    if (user != null) {
      showEmailVerificationPopup(
        context,
        userEmail: user.email,
        onVerifyPressed: (String email) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opening email app...'),
              backgroundColor: Colors.green,
            ),
          );
        },
        onResendPressed: () async {
          Navigator.of(context).pop();
          await authNotifier.resendVerificationEmail();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Verification email sent!'),
                backgroundColor: Colors.blue,
              ),
            );
          }
        },
        onSkipPressed: () {
          Navigator.of(context).pop();
        },
      );
    }
  }

  void _dismissBanner(WidgetRef ref) {
    final authNotifier = ref.read(authProvider.notifier);
    authNotifier.markVerificationPopupShown();
  }
}
