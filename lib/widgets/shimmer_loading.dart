import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/colors.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.border,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class ProfessionalCardShimmer extends StatelessWidget {
  const ProfessionalCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        3,
        (_) => Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerBox(width: 180, height: 110, borderRadius: 12),
              const SizedBox(height: 8),
              const ShimmerBox(width: 120, height: 14),
              const SizedBox(height: 6),
              const ShimmerBox(width: 80, height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class ListTileShimmer extends StatelessWidget {
  final int count;
  const ListTileShimmer({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        count,
        (_) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const ShimmerBox(width: 64, height: 64, borderRadius: 12),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ShimmerBox(width: 140, height: 14),
                  const SizedBox(height: 6),
                  const ShimmerBox(width: 100, height: 12),
                  const SizedBox(height: 6),
                  const ShimmerBox(width: 80, height: 12),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
