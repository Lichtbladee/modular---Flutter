import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../shared/presentation/widgets/app_navigation.dart';

class NetworkPage extends StatelessWidget {
  const NetworkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveLayout.isMobile(context)
          ? AppBar(
              title: const Text('My Network'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/home'),
              ),
            )
          : null,
      body: ResponsiveLayout(
        mobile: const _MobileNetwork(),
        desktop: const _DesktopNetwork(),
      ),
      bottomNavigationBar: ResponsiveLayout.isMobile(context)
          ? const AppNavigation()
          : null,
    );
  }
}

class _MobileNetwork extends StatelessWidget {
  const _MobileNetwork();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'My Network',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Grow your professional network',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _DesktopNetwork extends StatelessWidget {
  const _DesktopNetwork();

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
            const Text('My Network'),
          ],
        ),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people, size: 128, color: Colors.grey),
            SizedBox(height: 24),
            Text(
              'My Network',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Grow and manage your professional network',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
