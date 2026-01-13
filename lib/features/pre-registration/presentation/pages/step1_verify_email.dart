import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/users_info.dart';
import 'package:my_app/features/pre-registration/presentation/repository/verification_repository.dart';
import 'package:my_app/features/pre-registration/presentation/widgets/code_verification_widget.dart';
import 'package:my_app/features/pre-registration/presentation/widgets/email_verification_widget.dart';

class Step1VerifyEmail extends StatefulWidget {
  final VoidCallback onVerified;

  const Step1VerifyEmail({super.key, required this.onVerified});

  @override
  State<Step1VerifyEmail> createState() => _Step1VerifyEmailState();
}

class _Step1VerifyEmailState extends State<Step1VerifyEmail> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final VerificationRepository _repo = VerificationRepository();

  bool codeSent = false;
  bool emailVerified = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // ✅ Load from session if already verified
    final user = UserSession().currentUser;
    if (user != null) {
      _emailController.text = user.email;
      emailVerified = user.isEmailVerified;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains("@")) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid email.")),
      );
      return;
    }

    setState(() => isLoading = true);
    final result = await _repo.sendVerificationEmail(email);
    setState(() => isLoading = false);

    if (result.success) {
      setState(() => codeSent = true);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _resendCode() async {
    final email = _emailController.text.trim();
    setState(() => isLoading = true);
    final result = await _repo.resendVerificationEmail(email);
    setState(() => isLoading = false);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _verifyCode() async {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();

    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid 6-digit code.")),
      );
      return;
    }

    setState(() => isLoading = true);
    final result = await _repo.verifyCode(email, code);
    setState(() => isLoading = false);

    if (result.success) {
      setState(() => emailVerified = true);

      // ✅ Update session
      final current = UserSession().currentUser;
      if (current != null) {
        final updatedUser = current.copyWith(isEmailVerified: true);
        UserSession().setUser(updatedUser);
      }

      widget.onVerified();
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _skip() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("You skipped email verification.")),
    );
    widget.onVerified();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ Branding header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.linkedInBlue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Image.asset(
                      'assets/images/logo1.png',
                      height: 20,
                      width: 20,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'VenGuild',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.linkedInBlack,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ✅ Icon
              CircleAvatar(
                radius: 36,
                backgroundColor: AppTheme.linkedInBlue.withOpacity(0.1),
                child: Icon(
                  emailVerified ? Icons.mark_email_read : Icons.mark_email_unread,
                  size: 40,
                  color: emailVerified ? Colors.green : AppTheme.linkedInBlue,
                ),
              ),
              const SizedBox(height: 24),

              // ✅ Title
              Text(
                emailVerified ? 'Verified Email' : 'Please Verify Your Email',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: emailVerified ? Colors.green[700] : AppTheme.linkedInBlack,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                emailVerified
                    ? 'Your email has been verified'
                    : 'to continue Pre-Registration',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.linkedInGray,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // ✅ Conditional UI
              if (emailVerified)
                // 🔒 Locked email (verified state)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.linkedInLightGray,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.email, size: 20, color: Colors.green[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _emailController.text,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (!codeSent)
                EmailVerificationWidget(
                  controller: _emailController,
                  onSendCode: _sendCode,
                )
              else
                Column(
                  children: [
                    // 🔒 Locked email while waiting for code
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.linkedInLightGray,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.email, size: 20, color: AppTheme.linkedInGray),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _emailController.text,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    CodeVerificationWidget(
                      codeController: _codeController,
                      onConfirm: _verifyCode,
                      onResend: _resendCode,
                      onSkip: _skip,
                    ),
                  ],
                ),
            ],
          ),
        ),

        // ✅ Loading Overlay
        if (isLoading)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }
}
