
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screens/profile/profile_display_screen.dart';
import '../theme/app_colors.dart';

class AppHeader extends StatelessWidget {
  final bool showBackButton;
  final VoidCallback? onProfileReturn;

  const AppHeader({
    super.key,
    this.showBackButton = false,
    this.onProfileReturn,
  });

  void showMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        void selectItem(String title) {
          Navigator.pop(sheetContext);

          if (title == 'My Profile') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileDisplayScreen(),
              ),
            ).then((_) {
              onProfileReturn?.call();
            });
          }
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('My Profile'),
                onTap: () => selectItem('My Profile'),
              ),
              ListTile(
                leading: const Icon(Icons.tune),
                title: const Text('Personalization'),
                onTap: () => selectItem('Personalization'),
              ),
              ListTile(
                leading: const Icon(Icons.directions_boat_outlined),
                title: const Text('Boat Information'),
                onTap: () => selectItem('Boat Information'),
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                onTap: () => selectItem('Settings'),
              ),
              ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('Help & About'),
                onTap: () => selectItem('Help & About'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sign Out'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await FirebaseAuth.instance.signOut();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 82,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: IconButton(
              onPressed: () {
                if (showBackButton) {
                  Navigator.pop(context);
                } else {
                  showMenu(context);
                }
              },
              icon: Icon(
                showBackButton ? Icons.arrow_back : Icons.menu,
              ),
              color: AppColors.navy,
              iconSize: 34,
            ),
          ),
          Expanded(
            child: Center(
              child: Transform.translate(
                offset: const Offset(-8, 0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.cream.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Text(
                      'FAIR CURRENTS',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: 'Goudy',
                        fontStyle: FontStyle.italic,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        height: 0.85,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
