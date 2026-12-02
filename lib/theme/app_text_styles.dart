
import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  // Profile identity: person, boat, and homeport
  static const TextStyle profileTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.navy,
  );

  // Secondary profile information: email and coordinates
  static final TextStyle profileSecondary = TextStyle(
    fontSize: 18,
    color: AppColors.navy.withValues(alpha: 0.7),
  );

  // Standard text: messages and navigation labels
  static const TextStyle standard = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.navy,
  );
}
