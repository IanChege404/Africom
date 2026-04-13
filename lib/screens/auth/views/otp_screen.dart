import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/auth_provider.dart';
import 'package:afri_commerce/route/route_constants.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  late FocusNode _focusNode;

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

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Verify OTP"),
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
                    "Enter Verification Code",
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    "We sent a 6-digit code to ${authProvider.tempPhone ?? 'your phone'}",
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: defaultPadding * 2),

                  // OTP Input Field using Pinput
                  Pinput(
                    focusNode: _focusNode,
                    controller: _otpController,
                    length: 6,
                    defaultPinTheme: PinTheme(
                      width: 56,
                      height: 56,
                      textStyle: Theme.of(context).textTheme.headlineSmall!,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context)
                                  .inputDecorationTheme
                                  .enabledBorder
                                  ?.borderSide
                                  .color ??
                              Colors.grey,
                        ),
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                      ),
                    ),
                    focusedPinTheme: PinTheme(
                      width: 56,
                      height: 56,
                      textStyle: Theme.of(context).textTheme.headlineSmall!,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).primaryColor,
                          width: 2,
                        ),
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                      ),
                    ),
                    submittedPinTheme: PinTheme(
                      width: 56,
                      height: 56,
                      textStyle: Theme.of(context).textTheme.headlineSmall!,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .primaryColor
                            .withValues(alpha: 0.1),
                        border: Border.all(
                          color: Theme.of(context).primaryColor,
                        ),
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                      ),
                    ),
                    onCompleted: (pin) {
                      if (pin.length == 6) {
                        _verifyOtp(context, authProvider, pin);
                      }
                    },
                    showCursor: true,
                    onChanged: (value) {
                      // Update UI if needed
                      setState(() {});
                    },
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
                          : const Text("Verify"),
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
    await authProvider.verifyOtp(otp);

    if (!mounted) return;

    if (authProvider.isAuthenticated) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        entryPointScreenRoute,
        (route) => false,
      );
    } else if (authProvider.error != null) {
      // Error is already displayed in the UI
      _otpController.clear();
      _focusNode.requestFocus();
    }
  }
}
