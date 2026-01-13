import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/features/auth/presentation/repository/user_repository.dart';

/// This will hold user profile data globally
final userProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = UserRepository();
  return repo.getMe();
});