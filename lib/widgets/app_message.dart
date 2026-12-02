
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppMessage {
  static void show(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: SizedBox(
            width: double.infinity,
            height: 62,
            child: Center(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.standard,
              ),
            ),
          ),
          backgroundColor: AppColors.panelCream,
          behavior: SnackBarBehavior.fixed,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 16,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
        ),
      );
  }
}
