import 'package:flutter/material.dart';
import 'package:my_app/core/utils/responsive_layout.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/features/pre-registration/presentation/pages/step5_add_addresses.dart';

import 'step1_verify_email.dart';
import 'step2_update_profile.dart';
import 'step3_add_education.dart';
import 'step4_add_experience.dart';

class PreRegistrationFlow extends StatefulWidget {
  const PreRegistrationFlow({super.key});

  @override
  State<PreRegistrationFlow> createState() => _PreRegistrationFlowState();
}

class _PreRegistrationFlowState extends State<PreRegistrationFlow> {
  int _currentStep = 0;
  late final List<Widget> steps;

  @override
  void initState() {
    super.initState();
    steps = [
      Step1VerifyEmail(onVerified: nextStep), // ✅ callback
      const Step2UpdateProfile(),
      const Step3AddEducation(),
      const Step4AddExperience(),
      Step5AddAddresses(onNext: nextStep), // ✅ fixed
    ];
  }

  void nextStep() {
    if (_currentStep < steps.length - 1) {
      setState(() => _currentStep++);
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Pre-Registration",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        backgroundColor: AppTheme.linkedInWhite,
        foregroundColor: AppTheme.linkedInBlack,
        elevation: 1,
      ),
      body: Column(
        children: [
          _buildProgressIndicator(context),
          Expanded(
            child: ResponsiveLayout(
              mobile: Padding(
                padding: const EdgeInsets.all(16.0),
                child: steps[_currentStep],
              ),
              desktop: Center(
                child: Container(
                  width: 600,
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: AppTheme.linkedInWhite,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: steps[_currentStep],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.linkedInWhite,
          border: Border(
            top: BorderSide(color: AppTheme.linkedInLightGray, width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (_currentStep > 0)
              OutlinedButton(
                onPressed: previousStep,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.linkedInGray,
                  side: BorderSide(color: AppTheme.linkedInGray),
                ),
                child: const Text("Back"),
              ),
            ElevatedButton(
              onPressed: nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.linkedInBlue,
                foregroundColor: AppTheme.linkedInWhite,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                _currentStep == steps.length - 1 ? "Finish" : "Next",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Top Progress Indicator
  Widget _buildProgressIndicator(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Text(
            "Step ${_currentStep + 1} of ${steps.length}",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.linkedInGray,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(steps.length, (index) {
              final bool isActive = index == _currentStep;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 24 : 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.linkedInBlue
                      : AppTheme.linkedInLightGray,
                  borderRadius: BorderRadius.circular(6),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
