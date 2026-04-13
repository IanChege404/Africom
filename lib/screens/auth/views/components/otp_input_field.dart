import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:afri_commerce/constants.dart';

class OtpInputField extends StatelessWidget {
  const OtpInputField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onCompleted,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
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
        borderRadius: BorderRadius.circular(defaultBorderRadious),
      ),
    );

    return Pinput(
      focusNode: focusNode,
      controller: controller,
      length: 6,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: defaultPinTheme.copyWith(
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(defaultBorderRadious),
        ),
      ),
      submittedPinTheme: defaultPinTheme.copyWith(
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          border: Border.all(
            color: Theme.of(context).primaryColor,
          ),
          borderRadius: BorderRadius.circular(defaultBorderRadious),
        ),
      ),
      onCompleted: onCompleted,
      showCursor: true,
      onChanged: onChanged,
    );
  }
}
