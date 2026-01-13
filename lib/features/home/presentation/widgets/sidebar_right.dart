import 'package:flutter/material.dart';

class SidebarRight extends StatelessWidget {
  const SidebarRight({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(   // ✅ Fix overflow
      child: Column(
        children: [
          _buildNewsCard(),
          const SizedBox(height: 16),
          _buildSuggestionsCard(),
          const SizedBox(height: 16),
          _buildAdCard(),
        ],
      ),
    );
  }

  Widget _buildNewsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'VenGuild News',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
              ],
            ),
            const SizedBox(height: 12),
            _buildNewsItem(
              'AI transforms workplace',
              '2d ago • 1,234 readers',
            ),
            _buildNewsItem(
              'Remote work trends 2024',
              '1d ago • 2,456 readers',
            ),
            _buildNewsItem(
              'Tech layoffs continue',
              '3d ago • 3,789 readers',
            ),
            _buildNewsItem(
              'New startup funding',
              '2d ago • 987 readers',
            ),
            _buildNewsItem(
              'Skills in demand',
              '4d ago • 1,567 readers',
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {},
              child: const Text('Show more'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsItem(String title, String subtitle) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add to your feed',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            _buildSuggestionItem(
              'Google',
              'Company • Technology',
              'Follow',
            ),
            _buildSuggestionItem(
              'Flutter',
              'Hashtag • 45,678 followers',
              'Follow',
            ),
            _buildSuggestionItem(
              'Sarah Johnson',
              'Software Engineer at Apple',
              'Connect',
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {},
              child: const Text('View all recommendations'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionItem(String name, String description, String action) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey[300],
            child: Text(
              name[0],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(60, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(
              action,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Promoted',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
                const Spacer(),
                Icon(Icons.more_horiz, size: 16, color: Colors.grey[600]),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Center(
                child: Icon(
                  Icons.image,
                  size: 48,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Boost your career with VenGuild Learning',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Learn in-demand skills with expert-led courses',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 36),
              ),
              child: const Text('Learn more'),
            ),
          ],
        ),
      ),
    );
  }
}
