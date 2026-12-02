
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class NavigationPanel extends StatelessWidget {
  final List<NavigationItem> items;

  const NavigationPanel({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        decoration: const BoxDecoration(
          color: AppColors.panelCream,
        ),
        child: Row(
          children: items.map((item) {
            return Expanded(
              child: InkWell(
                onTap: () => item.onTap(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 60,
                        height: 50,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: item.icon,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        height: 40,
                        child: Text(
                          item.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          softWrap: true,
                          style: AppTextStyles.standard,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class NavigationItem {
  final String label;
  final Widget icon;
  final VoidCallback onTap;

  const NavigationItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });
}
