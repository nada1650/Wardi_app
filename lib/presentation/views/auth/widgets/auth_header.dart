import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../widgets/app_logo.dart';
import '../../onboarding/widgets/language_toggle_button.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showLogo;
  final bool showLanguageToggle;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showLogo = true,
    this.showLanguageToggle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLanguageToggle) ...[
          const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              LanguageToggleButton(),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (showLogo) ...[
          const Center(
            child: AppLogo(
              size: 54,
              showTagline: false,
            ),
          ),
          const SizedBox(height: 24),
        ],
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.mutedText,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
