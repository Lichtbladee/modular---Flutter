import 'package:flutter/material.dart';
import 'create_post_widget.dart';
import 'post_widget.dart';

class FeedSection extends StatelessWidget {
  const FeedSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const CreatePostWidget(),
        const SizedBox(height: 16),
        _buildSortOptions(),
        const SizedBox(height: 16),
        ..._buildPosts(),
      ],
    );
  }

  Widget _buildSortOptions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Text('Sort by: '),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {},
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Top'),
                  Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPosts() {
    final posts = [
      PostData(
        authorName: 'Sarah Johnson',
        authorTitle: 'Software Engineer at Google',
        timeAgo: '2h',
        content: 'Excited to share that I\'ve just completed my first year at Google! The learning curve has been incredible, and I\'m grateful for the amazing team I work with. Looking forward to more challenges ahead! 🚀',
        likes: 127,
        comments: 23,
        shares: 5,
        hasImage: false,
      ),
      PostData(
        authorName: 'Michael Chen',
        authorTitle: 'Product Manager at Microsoft',
        timeAgo: '4h',
        content: 'Just launched our new feature that will help millions of users be more productive. The journey from idea to production took 8 months, but seeing the positive user feedback makes it all worth it!',
        likes: 89,
        comments: 15,
        shares: 12,
        hasImage: true,
      ),
      PostData(
        authorName: 'Emily Rodriguez',
        authorTitle: 'UX Designer at Apple',
        timeAgo: '6h',
        content: 'Design thinking workshop completed! Had an amazing time collaborating with cross-functional teams. Here are my key takeaways:\n\n1. Always start with user research\n2. Prototype early and often\n3. Embrace feedback and iterate\n\nWhat are your favorite design principles?',
        likes: 203,
        comments: 41,
        shares: 18,
        hasImage: false,
      ),
      PostData(
        authorName: 'David Kim',
        authorTitle: 'Data Scientist at Netflix',
        timeAgo: '8h',
        content: 'Machine learning models in production: 5 lessons learned the hard way. Sharing my experience to help other data scientists avoid common pitfalls.',
        likes: 156,
        comments: 28,
        shares: 35,
        hasImage: true,
      ),
    ];

    return posts.map((post) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PostWidget(post: post),
    )).toList();
  }
}

class PostData {
  final String authorName;
  final String authorTitle;
  final String timeAgo;
  final String content;
  final int likes;
  final int comments;
  final int shares;
  final bool hasImage;

  PostData({
    required this.authorName,
    required this.authorTitle,
    required this.timeAgo,
    required this.content,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.hasImage,
  });
}
