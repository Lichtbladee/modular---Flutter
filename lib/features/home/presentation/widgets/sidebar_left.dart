import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_app/core/utils/users_info.dart';

class SidebarLeft extends StatelessWidget {
  const SidebarLeft({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildProfileCard(context),
        const SizedBox(height: 16),
        _buildRecentCard(),
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context) {
  return Card(
    child: Column(
      children: [
        // ✅ Cover photo
        Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primary.withOpacity(0.7),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -30),
          child: Column(
            children: [
              // ✅ Profile photo
              CircleAvatar(
                radius: 36,
                backgroundColor: Colors.grey[300],
                backgroundImage: UserSession().currentUser?.profilePhoto != null
                    ? NetworkImage(UserSession().currentUser!.profilePhoto!)
                    : null,
                child: UserSession().currentUser?.profilePhoto == null
                    ? const Icon(Icons.person, size: 36)
                    : null,
              ),
              const SizedBox(height: 8),

              // ✅ Full name (reactive)
              InkWell(
                onTap: () => context.go('/profile'),
                child: AnimatedBuilder(
                  animation: UserSession(),
                  builder: (context, _) {
                    final fullName =
                        UserSession().currentUser?.fullName ?? "";
                    return Text(
                      fullName.isNotEmpty ? fullName : "Your Name",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 4),

              // ✅ Headline (reactive, fallback text)
              AnimatedBuilder(
                animation: UserSession(),
                builder: (context, _) {
                  final headline = UserSession().currentUser?.headline ?? "";
                  return Text(
                    headline.isNotEmpty
                        ? headline
                        : "Add a headline to your profile",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  );
                },
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // ✅ Stats row (dummy for now)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStat('Profile views', '125'),
              _buildStat('Post impressions', '1,234'),
            ],
          ),
        ),
        const Divider(height: 1),

        // ✅ "My items" row
        InkWell(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            width: double.infinity,
            child: Row(
              children: [
                const SizedBox(width: 16),
                const Icon(Icons.bookmark, size: 16),
                const SizedBox(width: 8),
                const Text(
                  'My items',
                  style: TextStyle(fontSize: 12),
                ),
                const Spacer(),
                Icon(Icons.arrow_forward_ios,
                    size: 12, color: Colors.grey[600]),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}


  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            _buildRecentItem(Icons.groups, 'Flutter Developers'),
            _buildRecentItem(Icons.business, 'Tech Startups'),
            _buildRecentItem(Icons.school, 'Computer Science'),
            _buildRecentItem(Icons.work, 'Software Engineering'),
            const SizedBox(height: 8),
            const Text(
              'Groups',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            _buildRecentItem(Icons.group, 'Flutter Community'),
            _buildRecentItem(Icons.group, 'Mobile Development'),
            const SizedBox(height: 8),
            const Text(
              'Events',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            _buildRecentItem(Icons.event, 'Flutter Conference 2024'),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {},
              child: const Text('Discover more'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentItem(IconData icon, String title) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
