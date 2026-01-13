import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
//import 'package:my_app/core/storage/pref_helper.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../shared/presentation/widgets/app_navigation.dart';
import '../../../shared/presentation/widgets/email_verification_banner.dart';
import '../widgets/feed_section.dart';
import '../widgets/sidebar_left.dart';
import '../widgets/sidebar_right.dart';
// import '../widgets/email_verification_popup.dart';
//import '../../../auth/presentation/providers/auth_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    // Show email verification popup after the widget is built
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _showVerificationPopupIfNeeded();
    // });
  }

//   Future<void> _showVerificationPopupIfNeeded() async {
//   final authNotifier = ref.read(authProvider.notifier);
//   final user = ref.read(authProvider).user;

//   // 🔹 Get values from PrefHelper
//   final email = await PrefHelper.getEmail() ?? user?.email ?? "";
//   final isVerified = await PrefHelper.getIsEmailVerified() ?? false;

//   // 🔹 Show popup only if NOT verified
//   if (!isVerified && authNotifier.shouldShowVerificationPopup) {
//     print("Showing verification popup for unverified email: $email");
//     print("isVerified from PrefHelper: $isVerified");
//     showEmailVerificationPopup(
//       context,
//       userEmail: email,

//       // ✅ Verify with backend
//       onVerifyPressed: (code) async {
//         final repo = VerificationRepository();
//         final result = await repo.verifyCode(email, code);

//         if (mounted) {
//           if (result.success) {
//             Navigator.of(context).pop();

//             // ✅ Update both state + SharedPreferences
            
//             await PrefHelper.saveUserProfile(
//               email: email,
//               firstName: await PrefHelper.getFirstName() ?? "",
//               middleName: await PrefHelper.getMiddleName(),
//               lastName: await PrefHelper.getLastName() ?? "",
//               suffix: await PrefHelper.getSuffix(),
//               profilePhoto: await PrefHelper.getProfilePhoto(),
//               coverPhoto: await PrefHelper.getCoverPhoto(),
//               headline: await PrefHelper.getHeadline(),
//               aboutMe: await PrefHelper.getAboutMe(),
//               mobileNumber: await PrefHelper.getMobileNumber(),
//               birthDate: await PrefHelper.getBirthDate(),
//               gender: await PrefHelper.getGender(),
//               isEmailVerified: true, // 👈 now true
//             );

//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text(result.message), backgroundColor: Colors.green),
//             );
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text(result.message), backgroundColor: Colors.red),
//             );
//           }
//         }
//       },

//       // ✅ Resend code (popup stays open)
//       onResendPressed: () async {
//         final repo = VerificationRepository();
//         final result = await repo.resendVerificationEmail(email);

//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(result.message),
//               backgroundColor: result.success ? Colors.blue : Colors.red,
//             ),
//           );
//         }
//       },

//       // ✅ Skip
//       onSkipPressed: () {
//         Navigator.of(context).pop();
//         authNotifier.skipVerification();
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('You can verify your email later in settings.'),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       },
//     );
//   }
// }




  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: ResponsiveLayout(
        mobile:  _MobileHome(),
        desktop:  _DesktopHome(),
      ),
    );
  }
}

class _MobileHome extends StatelessWidget {
  const _MobileHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Image.asset(
                  'assets/images/logo1.png',
                  height: 24,
                  width: 24,
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.message),
              onPressed: () {},
            ),
          ],
        ),
      ),
      body: const Column(
        children: [
            EmailVerificationBanner(),
            Expanded(child: FeedSection()),
        ],
      ),
      bottomNavigationBar: const AppNavigation(),
    );
  }
}

class _DesktopHome extends StatelessWidget {
  const _DesktopHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 56,
        title: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            children: [
              // VenGuild Logo
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Image.asset(
                  'assets/images/logo1.png',
                  height: 24,
                  width: 24,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 16),

              // Search Bar
              Expanded(
                flex: 2,
                child: Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search',
                      prefixIcon: Icon(Icons.search, size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // Navigation Icons
              const AppNavigation(isDesktop: true),
            ],
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(24),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Sidebar
              Expanded(
                flex: 2,
                child: SidebarLeft(),
              ),
              SizedBox(width: 24),

              // Main Feed
              Expanded(
                flex: 3,
                child: FeedSection(),
              ),
              SizedBox(width: 24),

              // Right Sidebar
              Expanded(
                flex: 2,
                child: SidebarRight(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
