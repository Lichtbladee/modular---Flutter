import 'package:flutter/material.dart';
import 'package:my_app/core/utils/responsive_layout.dart';
import 'package:my_app/features/pre-registration/presentation/widgets/update_profile_form.dart';

class Step2UpdateProfile extends StatelessWidget {
  const Step2UpdateProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _buildMobile(),
      desktop: _buildDesktop(),
    );
  }

  Widget _buildMobile() {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Step 2: Update Profile", style: TextStyle(fontSize: 20)),
            SizedBox(height: 16),
            UpdateProfileForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktop() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: const Padding(
          padding: EdgeInsets.all(32.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Step 2: Update Profile",
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 24),
                UpdateProfileForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
