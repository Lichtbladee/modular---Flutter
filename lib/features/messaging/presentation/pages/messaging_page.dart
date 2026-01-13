import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../shared/presentation/widgets/app_navigation.dart';

class MessagingPage extends StatelessWidget {
  const MessagingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveLayout.isMobile(context)
          ? AppBar(
              title: const Text('Messaging'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/home'),
              ),
            )
          : null,
      body: ResponsiveLayout(
        mobile: const _MobileMessaging(),
        desktop: const _DesktopMessaging(),
      ),
      bottomNavigationBar: ResponsiveLayout.isMobile(context)
          ? const AppNavigation()
          : null,
    );
  }
}

class _MobileMessaging extends StatelessWidget {
  const _MobileMessaging();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.message, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Messaging',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Stay connected with your network',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _DesktopMessaging extends StatelessWidget {
  const _DesktopMessaging();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/home'),
            ),
            const Text('Messaging'),
          ],
        ),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.message, size: 128, color: Colors.grey),
            SizedBox(height: 24),
            Text(
              'Messaging',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Stay connected with your professional network',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
