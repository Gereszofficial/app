import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../models/professional.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'rating_stars.dart';
import 'animated_pulse.dart';

class ProfessionalCard extends StatelessWidget {
  final Professional professional;
  final VoidCallback? onTap;
  final double? userLat;
  final double? userLng;

  const ProfessionalCard({
    super.key,
    required this.professional,
    this.onTap,
    this.userLat,
    this.userLng,
  });

  @override
  Widget build(BuildContext context) {
    final distance = (userLat != null && userLng != null)
        ? professional.distanceKm(userLat!, userLng!)
        : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              blurRadius: 12,
              offset: Offset(0, 4),
              color: AppColors.cardShadow,
            ),
          ],
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: professional.avatarUrl,
                    width: 180,
                    height: 110,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Shimmer.fromColors(
                      baseColor: AppColors.surface,
                      highlightColor: AppColors.border,
                      child: Container(color: AppColors.surface, height: 110),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColors.surface,
                      height: 110,
                      child: const Icon(Icons.person, size: 40, color: AppColors.textMuted),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OnlineDot(isOnline: professional.isOnline),
                          const SizedBox(width: 4),
                          Text(
                            professional.isOnline ? 'Elérhető' : 'Offline',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: professional.isOnline
                                  ? AppColors.online
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          professional.name,
                          style: AppTextStyles.bodySemiBold,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (professional.isVerified)
                        const Icon(Icons.verified,
                            size: 14, color: AppColors.primaryLight),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(professional.categoryName,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      RatingStars(
                        rating: professional.rating,
                        reviewCount: professional.reviewCount,
                        size: 12,
                      ),
                      const Spacer(),
                      if (distance != null)
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 11, color: AppColors.textMuted),
                            Text(
                              '${distance.toStringAsFixed(1)} km',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfessionalListTile extends StatelessWidget {
  final Professional professional;
  final VoidCallback? onTap;
  final double? userLat;
  final double? userLng;

  const ProfessionalListTile({
    super.key,
    required this.professional,
    this.onTap,
    this.userLat,
    this.userLng,
  });

  @override
  Widget build(BuildContext context) {
    final distance = (userLat != null && userLng != null)
        ? professional.distanceKm(userLat!, userLng!)
        : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
                blurRadius: 12, offset: Offset(0, 4), color: AppColors.cardShadow)
          ],
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: professional.avatarUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Shimmer.fromColors(
                      baseColor: AppColors.surface,
                      highlightColor: AppColors.border,
                      child: Container(color: AppColors.surface),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColors.surface,
                      child: const Icon(Icons.person, size: 32),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: OnlineDot(
                    isOnline: professional.isOnline,
                    size: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(professional.name,
                            style: AppTextStyles.bodySemiBold),
                      ),
                      if (professional.isVerified)
                        const Icon(Icons.verified,
                            size: 15, color: AppColors.primaryLight),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(professional.categoryName,
                      style: AppTextStyles.caption),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      RatingStars(
                          rating: professional.rating,
                          reviewCount: professional.reviewCount,
                          size: 13),
                      if (distance != null) ...[
                        const SizedBox(width: 10),
                        const Icon(Icons.location_on,
                            size: 12, color: AppColors.textMuted),
                        Text(
                          '${distance.toStringAsFixed(1)} km',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
