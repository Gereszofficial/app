import 'package:flutter/material.dart';
import '../models/service_request.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';

class RequestCard extends StatelessWidget {
  final ServiceRequest request;
  final String? professionalName;
  final VoidCallback? onTap;
  final VoidCallback? onRate;

  const RequestCard({
    super.key,
    required this.request,
    this.professionalName,
    this.onTap,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = request.status != RequestStatus.completed &&
        request.status != RequestStatus.cancelled;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? AppColors.primaryLight.withOpacity(0.4) : AppColors.border,
          ),
          boxShadow: const [
            BoxShadow(
                blurRadius: 8, offset: Offset(0, 2), color: AppColors.cardShadow)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _statusBadge(request.status),
                const Spacer(),
                Text(
                  _formatDate(request.createdAt),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(request.categoryName,
                style: AppTextStyles.bodySemiBold),
            const SizedBox(height: 4),
            Text(
              request.description,
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (professionalName != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.person, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(professionalName!,
                      style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary)),
                ],
              ),
            ],
            if (request.price != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.payments_outlined,
                      size: 14, color: AppColors.success),
                  const SizedBox(width: 4),
                  Text(
                    '${request.price!.toStringAsFixed(0)} Ft',
                    style: AppTextStyles.caption.copyWith(
                        color: AppColors.success, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
            if (request.status == RequestStatus.completed && onRate != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 38,
                child: OutlinedButton.icon(
                  onPressed: onRate,
                  icon: const Icon(Icons.star_outline, size: 16),
                  label: const Text('Értékelés írása'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warning,
                    side: const BorderSide(color: AppColors.warning),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(RequestStatus status) {
    String label;
    Color color;
    switch (status) {
      case RequestStatus.completed:
        label = 'Befejezett';
        color = AppColors.success;
      case RequestStatus.cancelled:
        label = 'Lemondva';
        color = AppColors.danger;
      case RequestStatus.searching:
        label = 'Keresés';
        color = AppColors.warning;
      case RequestStatus.onTheWay:
      case RequestStatus.accepted:
        label = 'Aktív';
        color = AppColors.primaryLight;
      case RequestStatus.inProgress:
        label = 'Folyamatban';
        color = AppColors.accent;
      default:
        label = 'Függőben';
        color = AppColors.textSecondary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Ma';
    if (diff.inDays == 1) return 'Tegnap';
    return '${dt.month}. ${dt.day}.';
  }
}
