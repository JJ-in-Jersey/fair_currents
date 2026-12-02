
import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../../theme/app_panel_style.dart';
import '../../theme/app_text_styles.dart';
import 'profile_info_row.dart';
import 'profile_location_row.dart';

class ProfilePanel extends StatelessWidget {
  final UserProfile profile;

  const ProfilePanel({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final boatDescription = [
      if (profile.boatYear != null) '${profile.boatYear}',
      if (profile.boatMakeModel != null)
        profile.boatMakeModel!,
    ].join(' ');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppPanelStyle.standard,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ProfileInfoRow(
            image: profile.avatarImageUrl != null
                ? Image.network(
                    profile.avatarImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Image.asset(
                      'assets/images/generic avatar.png',
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    'assets/images/generic avatar.png',
                    fit: BoxFit.cover,
                  ),
            details: [
              if (profile.fullName.trim().isNotEmpty)
                Text(
                  profile.fullName,
                  style: AppTextStyles.profileTitle,
                ),
              Text(
                profile.email,
                style: AppTextStyles.profileSecondary,
              ),
            ],
          ),

          if (profile.boatName != null &&
              profile.boatName!.isNotEmpty) ...[
            const SizedBox(height: 20),
            ProfileInfoRow(
              image: profile.boatImageUrl != null
                  ? Image.network(
                      profile.boatImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Image.asset(
                        'assets/images/generic sailboat.png',
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      'assets/images/generic sailboat.png',
                      fit: BoxFit.cover,
                    ),
              details: [
                Text(
                  profile.boatName!,
                  style: AppTextStyles.profileTitle,
                ),
                if (boatDescription.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    boatDescription,
                    style: AppTextStyles.profileSecondary,
                  ),
                ],
              ],
            ),
          ],

          if (profile.homeport != null &&
              profile.homeport!.trim().isNotEmpty) ...[
            const SizedBox(height: 20),
            if (profile.latitude != null &&
                profile.longitude != null)
              ProfileLocationRow(
                homeport: profile.homeport!,
                latitude: profile.latitude!,
                longitude: profile.longitude!,
              )
            else
              Text(
                profile.homeport!,
                textAlign: TextAlign.center,
                style: AppTextStyles.profileTitle,
              ),
          ],
        ],
      ),
    );
  }
}
