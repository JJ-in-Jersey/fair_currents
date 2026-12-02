import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

class AppIcon extends StatelessWidget {
  final Widget graphic;

  const AppIcon({
    super.key,
    required this.graphic,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppStyles.iconSize,
      height: AppStyles.iconSize,
      child: IconTheme(
        data: const IconThemeData(
          color: AppStyles.iconColor,
          size: AppStyles.iconSize,
        ),
        child: FittedBox(
          fit: BoxFit.contain,
          child: graphic,
        ),
      ),
    );
  }
}