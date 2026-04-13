import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/core/l10n/afri_localizations.dart';
import 'package:afri_commerce/providers/auth_provider.dart';

class LogInForm extends StatefulWidget {
  const LogInForm({
    super.key,
    required this.formKey,
    required this.phoneController,
    required this.passwordController,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController phoneController;
  final TextEditingController passwordController;

  @override
  State<LogInForm> createState() => _LogInFormState();
}

class _LogInFormState extends State<LogInForm> {
  bool _obscurePassword = true;
  String _selectedCountryCode = '+255';

  @override
  Widget build(BuildContext context) {
    final loc = AfriLocalizations.of(context);
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Form(
          key: widget.formKey,
          child: Column(
            children: [
              // Country Code Picker + Phone Number
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CountryCodePicker(
                      onChanged: (CountryCode countryCode) {
                        setState(() {
                          _selectedCountryCode = countryCode.dialCode ?? '+255';
                        });
                        authProvider.setCountryCode(_selectedCountryCode);
                      },
                      initialSelection: 'TZ',
                      favorite: const ['TZ', 'KE', 'UG'],
                      showCountryOnly: false,
                      showOnlyCountryWhenClosed: false,
                      alignLeft: false,
                      searchDecoration: InputDecoration(
                        hintText: 'Search country',
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(defaultBorderRadious),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: defaultPadding / 2),
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: widget.phoneController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return loc.phoneRequired;
                        }
                        if (value.length < 9) {
                          return 'Phone must be at least 9 digits';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText:
                            loc.phoneRequired.replaceAll(' is required', ''),
                        prefixText: _selectedCountryCode,
                        prefixIcon: const SizedBox(width: 0),
                        prefixStyle: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: defaultPadding),
              // Password Field
              TextFormField(
                controller: widget.passwordController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return loc.passwordRequired;
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: loc.passwordRequired.replaceAll(' is required', ''),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: defaultPadding * 0.75),
                    child: SvgPicture.asset(
                      "assets/icons/Lock.svg",
                      height: 24,
                      width: 24,
                      colorFilter: ColorFilter.mode(
                          Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .color!
                              .withValues(alpha: 0.3),
                          BlendMode.srcIn),
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color!
                          .withValues(alpha: 0.3),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              // Error message
              if (authProvider.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: defaultPadding / 2),
                  child: Text(
                    authProvider.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
