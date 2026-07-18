import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/providers/user_provider.dart';
import 'package:afri_commerce/screens/auth/views/components/otp_input_field.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  late FocusNode _focusNode;
  bool _shakeOtp = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    // Auto-focus on the OTP field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final loc = AfriLocalizations.of(context);

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(loc.verifyOtpTitle),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: size.height * 0.1),
                  // Header
                  Text(
                    loc.verifyOtpTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    "We sent a 6-digit verification code to",
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: defaultPadding / 4),
                  Text(
                    authProvider.tempPhone ?? 'your phone',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: defaultPadding),
                  Container(
                    padding: const EdgeInsets.all(defaultPadding / 2),
                    decoration: BoxDecoration(
                      color:
                          Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                    ),
                    child: Text(
                      'Demo OTP: 123456',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 2),

                  AnimatedSlide(
                    duration: const Duration(milliseconds: 110),
                    curve: Curves.easeInOut,
                    offset: _shakeOtp ? const Offset(0.03, 0) : Offset.zero,
                    child: OtpInputField(
                      focusNode: _focusNode,
                      controller: _otpController,
                      onCompleted: (pin) {
                        if (pin.length == 6) {
                          _verifyOtp(context, authProvider, pin);
                        }
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                  ),

                  const SizedBox(height: defaultPadding),

                  // Error Message
                  if (authProvider.error != null)
                    Container(
                      padding: const EdgeInsets.all(defaultPadding / 2),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Text(
                        authProvider.error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  const SizedBox(height: defaultPadding * 2),

                  // Resend Code Section
                  if (authProvider.otpResendCountdown > 0)
                    Column(
                      children: [
                        Text(
                          "Resend code in ${authProvider.otpResendCountdown}s",
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    )
                  else
                    GestureDetector(
                      onTap: authProvider.isLoading
                          ? null
                          : () {
                              authProvider.resendOtp();
                            },
                      child: Text(
                        "Didn't receive the code? Resend",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),

                  SizedBox(height: size.height * 0.15),

                  // Verify Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authProvider.isLoading ||
                              _otpController.text.length != 6
                          ? null
                          : () {
                              _verifyOtp(
                                  context, authProvider, _otpController.text);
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
                          : Text(loc.verifyOtpTitle),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _verifyOtp(
      BuildContext context, AuthProvider authProvider, String otp) async {
    final nav = GoRouter.of(context);
    final userProvider = context.read<UserProvider>();

    await authProvider.verifyOtp(otp);

    if (!mounted) return;

    if (authProvider.phoneChangeVerified) {
      final updatedPhone = authProvider.user?.phone;
      if (updatedPhone != null && updatedPhone.isNotEmpty) {
        await userProvider.verifyPhone(updatedPhone);
      }
      authProvider.consumePhoneChangeVerification();
      if (!mounted) return;
      nav.pop(true);
      return;
    }

    if (authProvider.isAuthenticated) {
      if (authProvider.isSignupFlow) {
        nav.push('/profile-setup', extra: {
          'name': authProvider.tempName ?? '',
          'phone': authProvider.tempPhone ?? '',
          'password': authProvider.tempPassword ?? '',
        });
      } else {
        nav.go('/');
      }
    } else if (authProvider.error != null) {
      HapticFeedback.heavyImpact();
      setState(() {
        _shakeOtp = true;
      });
      await Future.delayed(const Duration(milliseconds: 120));
      if (mounted) {
        setState(() {
          _shakeOtp = false;
        });
      }
      _otpController.clear();
      _focusNode.requestFocus();
    }
  }
}
