
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../icons/app_icon.dart';
import '../../models/user_profile.dart';
import '../../services/profile_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_message.dart';
import '../../widgets/navigation_panel.dart';
import '../../widgets/profile/profile_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<UserProfile?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = ProfileService().getProfile();
  }

  void _refreshProfile() {
    setState(() {
      _profileFuture = ProfileService().getProfile();
    });
  }

  void showComingSoon(BuildContext context, String feature) {
    AppMessage.show(context, '$feature is coming soon.');
  }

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
                AppHeader(onProfileReturn: _refreshProfile),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 48,
                          ),
                          child: Align(
                            alignment: const Alignment(0, -0.16),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 400,
                              ),
                              child: FutureBuilder<UserProfile?>(
                                future: _profileFuture,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }

                                  if (snapshot.hasError) {
                                    return const Center(
                                      child: Text(
                                        'Unable to load your profile.',
                                      ),
                                    );
                                  }

                                  final profile = snapshot.data;

                                  if (profile == null) {
                                    return const Center(
                                      child: Text(
                                        'Welcome to Fair Currents!\n'
                                        'Open the menu to set up your profile.',
                                        textAlign: TextAlign.center,
                                      ),
                                    );
                                  }

                                  return ProfilePanel(profile: profile);
                                },
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                NavigationPanel(
                  items: [
                    NavigationItem(
                      label: 'WHEN & WHERE',
                      icon: AppIcon(
                        graphic: SvgPicture.asset(
                          'assets/icons/explore.svg',
                        ),
                      ),
                      onTap: () =>
                          showComingSoon(context, 'WHEN & WHERE'),
                    ),
                    NavigationItem(
                      label: 'SHARE',
                      icon: AppIcon(
                        graphic: SvgPicture.asset(
                          'assets/icons/share.svg',
                        ),
                      ),
                      onTap: () => showComingSoon(context, 'SHARE'),
                    ),
                    NavigationItem(
                      label: 'COFFEE',
                      icon: AppIcon(
                        graphic: SvgPicture.asset(
                          'assets/icons/coffee.svg',
                        ),
                      ),
                      onTap: () => showComingSoon(context, 'COFFEE'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
