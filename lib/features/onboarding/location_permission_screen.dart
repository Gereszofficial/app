import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

class LocationPermissionScreen extends ConsumerWidget {
  const LocationPermissionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              const Spacer(),
              // Animated illustration
              _LocationIllustration()
                  .animate()
                  .scale(begin: const Offset(0.8, 0.8), duration: 600.ms, curve: Curves.elasticOut)
                  .fadeIn(duration: 400.ms),
              const SizedBox(height: 40),
              Text(
                'Engedélyezd a\nhelymeghatározást',
                style: AppTextStyles.h3,
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0, delay: 200.ms),
              const SizedBox(height: 16),
              Text(
                'Így automatikusan a közeledben\nlévő szakembereket mutatjuk.',
                style: AppTextStyles.bodyLarge
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 300.ms),
              const Spacer(),
              Column(
                children: [
                  PrimaryButton(
                    label: 'Engedélyezem',
                    icon: Icons.location_on,
                    onPressed: () {
                      ref.read(authProvider.notifier).grantLocationPermission();
                    },
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'Most ne',
                    onPressed: () {
                      // Grant anyway for the demo — location is mocked
                      ref.read(authProvider.notifier).grantLocationPermission();
                    },
                    borderColor: AppColors.border,
                    foregroundColor: AppColors.textSecondary,
                  ),
                ],
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0, delay: 400.ms),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Concentric circles
        for (final record in [
          (200.0, 0.08),
          (160.0, 0.12),
          (120.0, 0.18),
        ])
          Container(
            width: record.$1,
            height: record.$1,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withOpacity(record.$2),
            ),
          ),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.location_on, color: Colors.white, size: 44),
        ),
      ],
    );
  }
}
