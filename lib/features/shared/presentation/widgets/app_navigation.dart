import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppNavigation extends StatelessWidget {
  final bool isDesktop;

  const AppNavigation({
    super.key,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    return isDesktop ? _DesktopNavigation() : _MobileNavigation();
  }
}

class _MobileNavigation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Colors.grey,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: 'My Network',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.add_box),
          label: 'Post',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.app_registration),
          label: 'Pre-Reg',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications),
          label: 'Notifications',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.work),
          label: 'Jobs',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            context.go('/home');
            break;
          case 1:
            context.go('/network');
            break;
          case 2:
            _showPostDialog(context);
            break;
          case 3:
            context.go('/pre-registration'); // ✅ Fullscreen Pre-Registration page
            break;
          case 4:
            // TODO: Notifications page
            break;
          case 5:
            context.go('/jobs');
            break;
        }
      },
    );
  }
}

class _DesktopNavigation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _NavItem(
          icon: Icons.home,
          label: 'Home',
          onTap: () => context.go('/home'),
        ),
        _NavItem(
          icon: Icons.people,
          label: 'My Network',
          onTap: () => context.go('/network'),
        ),
        _NavItem(
          icon: Icons.work,
          label: 'Jobs',
          onTap: () => context.go('/jobs'),
        ),
        _NavItem(
          icon: Icons.app_registration,
          label: 'Pre-Reg',
          onTap: () => context.go('/pre-registration'), // ✅ Fullscreen Pre-Registration page
        ),
        _NavItem(
          icon: Icons.message,
          label: 'Messaging',
          onTap: () => context.go('/messaging'),
        ),
        _NavItem(
          icon: Icons.notifications,
          label: 'Notifications',
          onTap: () {}, // TODO: notifications
        ),
        const SizedBox(width: 16),
        _ProfileDropdown(),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileDropdown extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.person, size: 16),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_drop_down, size: 16),
        ],
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          onTap: () => context.go('/profile'),
          child: const Row(
            children: [
              Icon(Icons.person),
              SizedBox(width: 8),
              Text('View Profile'),
            ],
          ),
        ),
        const PopupMenuItem(
          child: Row(
            children: [
              Icon(Icons.settings),
              SizedBox(width: 8),
              Text('Settings'),
            ],
          ),
        ),
        PopupMenuItem(
          onTap: () async {
            // TODO: add PrefHelper.clearUserProfile() and sign out logic
            if (context.mounted) {
              context.go('/login');
            }
          },
          child: const Row(
            children: [
              Icon(Icons.logout),
              SizedBox(width: 8),
              Text('Sign Out'),
            ],
          ),
        ),
      ],
    );
  }
}

void _showPostDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Create a post'),
      content: const TextField(
        maxLines: 5,
        decoration: InputDecoration(
          hintText: 'What do you want to talk about?',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Post'),
        ),
      ],
    ),
  );
}
