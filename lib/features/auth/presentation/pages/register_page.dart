import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_app/features/auth/presentation/repository/register_repository.dart';
import 'package:my_app/features/auth/presentation/widgets/auth_authregform.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../widgets/auth_form.dart';
import '../widgets/auth_header.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: ResponsiveLayout(
        mobile:  _MobileRegister(),
        desktop:  _DesktopRegister(),
      ),
    );
  }
}

class _MobileRegister extends StatelessWidget {
  const _MobileRegister();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const AuthHeader(
              title: 'Join VenGuild',
              subtitle: 'Make the most of your professional life',
            ),
            const SizedBox(height: 32),
            AuthForm(
              isRegister: true,
              onSubmit: (email, password) {
                context.go('/home');
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Already on Venguild? '),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Sign in'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'By clicking Agree & Join, you agree to the VenGuild User Agreement, Privacy Policy, and Cookie Policy.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopRegister extends StatelessWidget {
  const _DesktopRegister();

  @override
  Widget build(BuildContext context) {
    return Row(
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
                    Icons.people,
                    size: 120,
                    color: Colors.white,
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Join your\nprofessional community',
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
        // Right side - Register form
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(48),
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AuthHeader(
                        title: 'Join Venguild',
                        subtitle: 'Make the most of your professional life',
                      ),
                      const SizedBox(height: 48),
                      AuthRegistrationForm(
                        isRegister: true,
                        onSubmit: (firstName, lastName, email, password, referralCode) async {
                          final repo = RegisterRepository();

                          try {
                            await repo.register(
                              email: email,
                              password: password,
                              firstname: firstName,
                              lastname: lastName,
                              referralCode: referralCode?.isNotEmpty == true ? referralCode : null,
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Registration successful")),
                            );

                            // ignore: use_build_context_synchronously
                            context.go('/login');
                          } on DioError catch (e) {
                            String message = "Registration failed";
                            if (e.response != null) {
                              message = e.response?.data["message"] ?? message;
                            }
                            print('Registering with: $firstName $lastName, $email, $password');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(message)),
                            );
                          }
                        },
                      ),
  
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already on VenGuild? '),
                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: const Text('Sign in'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'By clicking Agree & Join, you agree to the VenGuild User Agreement, Privacy Policy, and Cookie Policy.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
