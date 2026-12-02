
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class ProfileInfoRow extends StatelessWidget {
  final Widget image;
  final List<Widget> details;
  final double imageSize;

  const ProfileInfoRow({
    super.key,
    required this.image,
    required this.details,
    this.imageSize = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: imageSize,
                height: imageSize,
                child: image,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.navy,
                    width: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: details,
          ),
        ),
      ],
    );
  }
}
