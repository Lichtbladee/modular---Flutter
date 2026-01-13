import 'package:flutter/material.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LinkedIn Logo
        Row(
  children: [
    Image.asset(
      'assets/images/logo1.png',
      height: 120, // adjust size as needed
      width: 120,
      fit: BoxFit.cover,
    ),
    const SizedBox(width: 8),
    const Text(
      'enGuild',
      style: TextStyle(
        fontSize: 42,
        fontWeight: FontWeight.bold,
      ),
    ),
  ],
),
        const SizedBox(height: 32),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }
}
