
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_header.dart';

class AppPageLayout extends StatelessWidget {
  final Widget child;
  final Widget? bottomNavigation;
  final bool showBackButton;
  final VoidCallback? onProfileReturn;

  const AppPageLayout({
    super.key,
    required this.child,
    this.bottomNavigation,
    this.showBackButton = false,
    this.onProfileReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/fc III logo.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppHeader(
                  showBackButton: showBackButton,
                  onProfileReturn: onProfileReturn,
                ),
                Expanded(child: child),
                ?bottomNavigation,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
