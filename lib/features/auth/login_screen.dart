import 'package:clinix/features/auth/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../core/auth/auth_controller.dart';
import '../../ui/components/custom_button.dart';
import '../../ui/components/custom_textfield.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo or App Name
              const Text(
                'Clinix',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 32,
                  color: Color(0xFF4A90E2), // soft blue accent
                ),
              ),
              const SizedBox(height: 40),

              // Email TextField
              CustomTextField(
                controller: _emailCtrl,
                label: 'Email',
                hint: 'your@email.com',
              ),
              const SizedBox(height: 20),

              // Password TextField
              CustomTextField(
                controller: _passwordCtrl,
                label: 'Password',
                hint: '********',
                obscureText: true,
              ),
              const SizedBox(height: 30),

              // Login Button
              CustomButton(
  text: 'Login',
  loading: _loading,
  onPressed: () async {
  debugPrint('🟡 Login button pressed');

  final email = _emailCtrl.text.trim();
  final password = _passwordCtrl.text.trim();

  debugPrint('📧 Email: $email');
  debugPrint('🔑 Password length: ${password.length}');

  if (email.isEmpty || password.isEmpty) {
    debugPrint('❌ Email / password kosong');
    return;
  }

  setState(() => _loading = true);

  try {
    final controller =
        ref.read(authControllerProvider.notifier);

    debugPrint('🟡 Calling login()');
    await controller.login(email, password);
    debugPrint('✅ Login success');

    debugPrint('🟡 Calling getRedirectRoute()');
    final route = await controller.getRedirectRoute();
    debugPrint('➡️ Redirect route: $route');

    if (mounted) {
      debugPrint('🚀 Navigating to $route');
      context.go(route);
    }
  } catch (e, st) {
    debugPrint('🔥 ERROR: $e');
    debugPrintStack(stackTrace: st);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Login failed: $e')),
    );
  } finally {
    if (mounted) setState(() => _loading = false);
  }
},

),

              const SizedBox(height: 20),

              // Optional: Login with Google (subtle button)
              ElevatedButton.icon(
                icon: const FaIcon(
                  FontAwesomeIcons.google,
                  color: Colors.white,
                  size: 18,
                ),

                label: const Text(

                  'Login with Google',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[700],
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                onPressed: () async {
                  try {
                  print("test login");
                  await ref
                      .read(authControllerProvider.notifier)
                      .loginWithGoogle();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Google login failed: $e')),
                  );
                }
                },
              ),

              const SizedBox(height: 20),


              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't Have Account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Register",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ]
              ),
            ],
          ),
        ),
      ),
    );
  }
}
