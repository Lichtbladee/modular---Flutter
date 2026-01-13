import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../shared/presentation/widgets/app_navigation.dart';

class JobsPage extends StatelessWidget {
  const JobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveLayout.isMobile(context)
          ? AppBar(
              title: const Text('Jobs'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/home'),
              ),
            )
          : null,
      body: ResponsiveLayout(
        mobile: const _MobileJobs(),
        desktop: const _DesktopJobs(),
      ),
      bottomNavigationBar: ResponsiveLayout.isMobile(context)
          ? const AppNavigation()
          : null,
    );
  }
}

class _MobileJobs extends StatelessWidget {
  const _MobileJobs();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Jobs',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Find your dream job',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _DesktopJobs extends StatelessWidget {
  const _DesktopJobs();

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
            const Text('Jobs'),
          ],
        ),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work, size: 128, color: Colors.grey),
            SizedBox(height: 24),
            Text(
              'Jobs',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Search and apply for your dream job',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
