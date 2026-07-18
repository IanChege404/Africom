import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/screens/auth/views/components/sign_up_form.dart';
import 'package:afri_commerce/providers/auth_provider.dart';

import '../../../constants.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _passwordController;
  bool _agreeToTerms = false;
  String _selectedCountryCode = '+255';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AfriLocalizations.of(context);
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                Image.asset(
                  "assets/images/signUp_dark.png",
                  height: MediaQuery.of(context).size.height * 0.35,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.signupTitle,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        loc.signupSubtitle,
                      ),
                      const SizedBox(height: defaultPadding),
                      SignUpForm(
                        formKey: _formKey,
                        nameController: _nameController,
                        phoneController: _phoneController,
                        passwordController: _passwordController,
                        selectedCountryCode: _selectedCountryCode,
                        onCountryCodeChanged: (code) {
                          setState(() {
                            _selectedCountryCode = code;
                          });
                        },
                      ),
                      const SizedBox(height: defaultPadding),
                      Row(
                        children: [
                          Checkbox(
                            onChanged: (value) {
                              setState(() {
                                _agreeToTerms = value ?? false;
                              });
                            },
                            value: _agreeToTerms,
                          ),
                          Expanded(
                            child: Wrap(
                              children: [
                                Text("I agree with the "),
                                Semantics(
                                  link: true,
                                  label: 'Terms of service',
                                  onTap: () {
                                    context.push('/terms-of-service');
                                  },
                                  child: GestureDetector(
                                    onTap: () {
                                      context.push('/terms-of-service');
                                    },
                                    child: Text(
                                      "Terms of service",
                                      style: const TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                Text(" & "),
                                Semantics(
                                  link: true,
                                  label: 'Privacy policy',
                                  onTap: () {
                                    context.push('/privacy-policy');
                                  },
                                  child: GestureDetector(
                                    onTap: () {
                                      context.push('/privacy-policy');
                                    },
                                    child: Text(
                                      "privacy policy",
                                      style: const TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                const Text("."),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: defaultPadding * 2),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: !_agreeToTerms || authProvider.isLoading
                              ? null
                              : () async {
                                  if (_formKey.currentState!.validate()) {
                                    final name = _nameController.text;
                                    final phone = _phoneController.text;
                                    final password = _passwordController.text;

                                    authProvider
                                        .setCountryCode(_selectedCountryCode);
                                    final nav = GoRouter.of(context);
                                    await authProvider.signup(
                                        name, phone, password);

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
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(loc.commonContinue),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Do you have an account?"),
                          TextButton(
                            onPressed: () {
                              context.push('/login');
                            },
                            child: Text(loc.loginTitle),
                          )
                        ],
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
