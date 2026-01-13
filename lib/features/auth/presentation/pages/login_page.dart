import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_app/features/auth/presentation/repository/login_repository.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../widgets/auth_form.dart';
import '../widgets/auth_header.dart';




class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: ResponsiveLayout(
        mobile:  _MobileLogin(),
        desktop:  _DesktopLogin(),
      ),
    );
  }
}

class _MobileLogin extends StatelessWidget {
 
  const _MobileLogin();
  
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: InteractiveViewer(
        minScale: 0.8,
        maxScale: 2.5,
        panEnabled: true,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Spacer(),
              const AuthHeader(
                title: 'Sign in',
                subtitle: 'Stay updated on your professional world',
              ),
              const SizedBox(height: 32),
              AuthForm(
                  onSubmit: (email, password) async {
                    final repo = LoginRepository();
                    try {
                      await repo.login(email, password);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Login successful")),
                      );
                      context.go('/pre-registration');
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  },
                ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => context.go('/register'),
                child: const Text('New to VenGuild? Join now'),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopLogin extends StatelessWidget {
  
  const _DesktopLogin();

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      minScale: 0.8,
      maxScale: 2.5,
      panEnabled: true,
      child: Row(
        children: [
          // Left side - Hero section
          Expanded(
            flex: 3,
            child: Container(
              color: Theme.of(context).colorScheme.primary,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.business_center,
                      size: 120,
                      color: Colors.white,
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Welcome to your\nprofessional community',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Right side - Login form
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AuthHeader(
                        title: 'Sign in',
                        subtitle: 'Stay updated on your professional world',
                      ),
                      const SizedBox(height: 48),
                      AuthForm(
                        onSubmit: (email, password) async {
                          final repo = LoginRepository();
                            try {
                              await repo.login(email, password);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Login successful")),
                              );
                              context.go('/home');
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                      ),
                      const SizedBox(height: 32),
                      TextButton(
                        onPressed: () => context.go('/register'),
                        child: const Text('New to VenGuild? Join now'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
