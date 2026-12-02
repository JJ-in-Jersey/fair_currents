import 'package:flutter/material.dart';
import '../../theme/app_text_styles.dart';

class ProfileLocationRow extends StatelessWidget {
  final String homeport;
  final double latitude;
  final double longitude;

  const ProfileLocationRow({
    super.key,
    required this.homeport,
    required this.latitude,
    required this.longitude,
  });

  String get formattedCoordinates {
    final latDirection = latitude >= 0 ? 'N' : 'S';
    final lonDirection = longitude >= 0 ? 'E' : 'W';

    return '${latitude.abs().toStringAsFixed(4)}° $latDirection'
        ' · '
        '${longitude.abs().toStringAsFixed(4)}° $lonDirection';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          homeport,
          textAlign: TextAlign.center,
          style: AppTextStyles.profileTitle,
        ),
        const SizedBox(height: 4),
        Text(
          formattedCoordinates,
          textAlign: TextAlign.center,
          style: AppTextStyles.profileSecondary,
        ),
      ],
    );
  }
}