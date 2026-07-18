import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/providers/auth_provider.dart';

import 'components/login_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController _phoneController;
  late TextEditingController _passwordController;
  String _selectedCountryCode = '+255';

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final loc = AfriLocalizations.of(context);

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                Image.asset(
                  "assets/images/login_dark.png",
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.loginTitle,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        loc.loginSubtitle,
                      ),
                      const SizedBox(height: defaultPadding),
                      LogInForm(
                        formKey: _formKey,
                        phoneController: _phoneController,
                        passwordController: _passwordController,
                        selectedCountryCode: _selectedCountryCode,
                        onCountryCodeChanged: (code) {
                          setState(() {
                            _selectedCountryCode = code;
                          });
                        },
                      ),
                      Align(
                        child: TextButton(
                          child: Text(loc.forgotPasswordTitle),
                          onPressed: () {
                            context.push('/password-recovery');
                          },
                        ),
                      ),
                      SizedBox(
                        height: size.height > 700
                            ? size.height * 0.1
                            : defaultPadding,
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: authProvider.isLoading
                              ? null
                              : () async {
                                  if (_formKey.currentState!.validate()) {
                                    final phone = _phoneController.text;
                                    final password = _passwordController.text;
                                    final nav = GoRouter.of(context);

                                    authProvider
                                        .setCountryCode(_selectedCountryCode);
                                    await authProvider.loginWithPhone(
                                        phone, password);

                                    if (!mounted) return;
                                    if (authProvider.error == null) {
                                      nav.push('/otp');
                                    }
                                  }
                                },
                          child: authProvider.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(loc.logInAction),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account?"),
                          TextButton(
                            onPressed: () {
                              context.push('/signup');
                            },
                            child: Text(loc.signupTitle),
                          )
                        ],
                      ),
                      const SizedBox(height: defaultPadding),
                      // Social Login Divider
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'OR',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.outline,
                                  ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: defaultPadding),
                      // Sign in with Apple (Required if any social login exists)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: authProvider.isLoading
                              ? null
                              : () async {
                                  final nav = GoRouter.of(context);
                                  final scaffold = ScaffoldMessenger.of(context);
                                  final colorScheme = Theme.of(context).colorScheme;
                                  await authProvider.signInWithApple();
                                  if (!mounted) return;
                                  if (authProvider.isAuthenticated) {
                                    nav.go('/');
                                  } else if (authProvider.error != null) {
                                    scaffold.showSnackBar(
                                      SnackBar(
                                        content: Text(authProvider.error!),
                                        backgroundColor: colorScheme.error,
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(Icons.apple, size: 24),
                          label: const Text('Sign in with Apple'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      // Sign in with Google
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: authProvider.isLoading
                              ? null
                              : () async {
                                  final nav = GoRouter.of(context);
                                  final scaffold = ScaffoldMessenger.of(context);
                                  final colorScheme = Theme.of(context).colorScheme;
                                  await authProvider.signInWithGoogle();
                                  if (!mounted) return;
                                  if (authProvider.isAuthenticated) {
                                    nav.go('/');
                                  } else if (authProvider.error != null) {
                                    scaffold.showSnackBar(
                                      SnackBar(
                                        content: Text(authProvider.error!),
                                        backgroundColor: colorScheme.error,
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(Icons.g_mobiledata, size: 24),
                          label: const Text('Sign in with Google'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
