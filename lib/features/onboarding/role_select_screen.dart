import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';

class RoleSelectScreen extends ConsumerWidget {
  const RoleSelectScreen({super.key});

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
              // Logo & title
              Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.handshake_outlined,
                        color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 20),
                  Text('LokálPro', style: AppTextStyles.h2),
                  const SizedBox(height: 8),
                  Text(
                    'A leggyorsabb módja,\nhogy szakembert találj',
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: -0.2, end: 0, duration: 500.ms),
              const Spacer(),
              // Role cards
              Column(
                children: [
                  _RoleCard(
                    emoji: '🔍',
                    title: 'Szakembert keresek',
                    subtitle: 'Gyorsan találok megbízható helyi szakembert',
                    color: AppColors.primary,
                    onTap: () => ref
                        .read(authProvider.notifier)
                        .selectRole(UserRole.customer),
                  ),
                  const SizedBox(height: 16),
                  _RoleCard(
                    emoji: '🔧',
                    title: 'Szakember vagyok',
                    subtitle: 'Megrendeléseket fogadok a körzetemből',
                    color: AppColors.accent,
                    onTap: () => ref
                        .read(authProvider.notifier)
                        .selectRole(UserRole.professional),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 500.ms)
                  .slideY(begin: 0.2, end: 0, delay: 300.ms, duration: 500.ms),
              const SizedBox(height: 24),
              Text(
                'Demo módban vagy — bármikor válthatsz',
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.25), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.h5.copyWith(color: color)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: AppTextStyles.body
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 16, color: color.withOpacity(0.6)),
          ],
        ),
      ),
    );
  }
}
