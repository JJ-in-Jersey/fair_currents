
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/user_profile.dart';
import '../../services/profile_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/profile/profile_panel.dart';
import '../../widgets/navigation_panel.dart';
import '../../widgets/app_page_layout.dart';
import 'profile_edit_screen.dart';

class ProfileDisplayScreen extends StatefulWidget {
  const ProfileDisplayScreen({super.key});

  @override
  State<ProfileDisplayScreen> createState() =>
      _ProfileDisplayScreenState();
}

class _ProfileDisplayScreenState extends State<ProfileDisplayScreen> {
  late Future<UserProfile?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<UserProfile?> _loadProfile() async {
    final profile = await ProfileService().getProfile();

    if (profile != null) {
      return profile;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return null;
    }

    return UserProfile(
      uid: user.uid,
      firstName: '',
      lastName: '',
      email: user.email ?? '',
    );
  }

  bool _hasCreatedProfile(UserProfile profile) {
    return profile.firstName.trim().isNotEmpty ||
        profile.lastName.trim().isNotEmpty ||
        (profile.boatName?.trim().isNotEmpty ?? false) ||
        profile.boatYear != null ||
        (profile.boatMakeModel?.trim().isNotEmpty ?? false) ||
        (profile.homeport?.trim().isNotEmpty ?? false) ||
        profile.latitude != null ||
        profile.longitude != null ||
        (profile.avatarImageUrl?.trim().isNotEmpty ?? false) ||
        (profile.boatImageUrl?.trim().isNotEmpty ?? false);
  }

  Future<void> _editProfile() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileEditScreen(),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        _profileFuture = _loadProfile();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      showBackButton: true,
      bottomNavigation: FutureBuilder<UserProfile?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          final profile = snapshot.data;

          final hasCreatedProfile =
              profile != null && _hasCreatedProfile(profile);

          return NavigationPanel(
            items: [
              NavigationItem(
                label: hasCreatedProfile
                    ? 'Edit Profile'
                    : 'Create Profile',
                icon: Icon(
                  hasCreatedProfile
                      ? Icons.edit
                      : Icons.person_add_alt_1,
                  color: AppColors.navy,
                  size: 42,
                ),
                onTap: _editProfile,
              ),
            ],
          );
        },
      ),
      child: Transform.translate(
        offset: const Offset(0, -41),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: FutureBuilder<UserProfile?>(
                future: _profileFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }

                  if (snapshot.hasError) {
                    return Text(
                      'Unable to load profile:\n${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    );
                  }

                  final profile = snapshot.data;

                  if (profile == null) {
                    return const Text('No signed-in user found.');
                  }

                  return ProfilePanel(profile: profile);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
