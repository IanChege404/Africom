import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/screens/auth/views/components/otp_input_field.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  int _step = 0;
  int _countdown = 60;
  String _countryCode = '+255';

  AfriLocalizations get loc => AfriLocalizations.of(context);

  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _phoneFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _otpFocusNode = FocusNode();

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _countdown = 60;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted || _step != 1) return false;
      setState(() {
        _countdown--;
      });
      return _countdown > 0;
    });
  }

  void _goToOtpStep() {
    if (!_phoneFormKey.currentState!.validate()) return;
    setState(() {
      _step = 1;
    });
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _otpFocusNode.requestFocus();
      }
    });
  }

  void _verifyOtp() {
    if (_otpController.text.length != 6) return;
    setState(() {
      _step = 2;
    });
  }

  void _resetPassword() {
    if (!_resetFormKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password reset successful')),
    );
    context.go('/login');
  }

  String get _formattedPhone => '$_countryCode${_phoneController.text}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.forgotPasswordTitle),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: AnimatedSwitcher(
            duration: defaultDuration,
            child: _step == 0
                ? _buildPhoneStep()
                : _step == 1
                    ? _buildOtpStep()
                    : _buildResetStep(),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneStep() {
    return Form(
      key: _phoneFormKey,
      child: Column(
        key: const ValueKey('phone_step'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.recoverAccountTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: defaultPadding / 2),
          const Text('Enter your phone number to receive a verification code.'),
          const SizedBox(height: defaultPadding * 1.5),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: CountryCodePicker(
                  onChanged: (countryCode) {
                    _countryCode = countryCode.dialCode ?? '+255';
                  },
                  initialSelection: 'TZ',
                  favorite: const ['TZ', 'KE', 'UG'],
                  showCountryOnly: false,
                  showOnlyCountryWhenClosed: false,
                  alignLeft: false,
                ),
              ),
              const SizedBox(width: defaultPadding / 2),
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return loc.phoneRequired;
                    }
                    if (value.trim().length < 9) {
                      return 'Enter a valid phone number';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    hintText: 'Phone number',
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _goToOtpStep,
              child: Text(loc.sendOtp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    return Column(
      key: const ValueKey('otp_step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.verifyOtpTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: defaultPadding / 2),
        Text('Enter the 6-digit code sent to $_formattedPhone'),
        const SizedBox(height: defaultPadding * 1.5),
        OtpInputField(
          controller: _otpController,
          focusNode: _otpFocusNode,
          onCompleted: (_) => _verifyOtp(),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: defaultPadding),
        if (_countdown > 0)
          Text('Resend code in ${_countdown}s')
        else
          TextButton(
            onPressed: _startCountdown,
            child: const Text('Resend OTP'),
          ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _otpController.text.length == 6 ? _verifyOtp : null,
            child: Text(loc.verifyOtpTitle),
          ),
        ),
      ],
    );
  }

  Widget _buildResetStep() {
    return Form(
      key: _resetFormKey,
      child: Column(
        key: const ValueKey('reset_step'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create new password',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: defaultPadding / 2),
          const Text('Your new password must be different from old password.'),
          const SizedBox(height: defaultPadding * 1.5),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return loc.passwordRequired;
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
            decoration: const InputDecoration(
              hintText: 'New password',
            ),
          ),
          const SizedBox(height: defaultPadding),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Confirm password is required';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
            decoration: const InputDecoration(
              hintText: 'Confirm password',
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _resetPassword,
              child: Text(loc.resetPassword),
            ),
          ),
        ],
      ),
    );
  }
}
