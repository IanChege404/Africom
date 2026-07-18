import 'package:flutter/material.dart';
import 'package:afri_commerce/components/check_mark.dart';

import '../../../../constants.dart';

class ColorDot extends StatelessWidget {
  const ColorDot({
    super.key,
    required this.color,
    this.colorName = 'Color',
    this.isActive = false,
    this.press,
  });
  final Color color;
  final String colorName;
  final bool isActive;
  final VoidCallback? press;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$colorName option${isActive ? ", selected" : ""}',
      selected: isActive,
      onTap: press,
      child: GestureDetector(
        onTap: press,
        child: AnimatedContainer(
          duration: defaultDuration,
          padding: EdgeInsets.all(isActive ? defaultPadding / 4 : 0),
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border:
                Border.all(color: isActive ? primaryColor : Colors.transparent),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                backgroundColor: color,
              ),
              AnimatedOpacity(
                opacity: isActive ? 1 : 0,
                duration: defaultDuration,
                child: const CheckMark(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
