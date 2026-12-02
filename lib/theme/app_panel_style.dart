import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppPanelStyle {
  static final BoxDecoration standard = BoxDecoration(
    color: AppColors.panelFill,
    borderRadius: BorderRadius.circular(AppColors.panelRadius),
    border: Border.all(
      color: AppColors.navy,
      width: AppColors.panelBorderWidth,
    ),
  );

  static final BoxDecoration bottomSheet = BoxDecoration(
    color: AppColors.panelCream,
    border: Border.all(
      color: AppColors.navy.withValues(alpha: 0.6),
      width: 1.5,
    ),
  );
}