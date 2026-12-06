import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/url_helper.dart';

class VerifiedSourceBadge extends StatelessWidget {
  final String sourceUrl;
  final String verificationDate;
  final String? label;

  const VerifiedSourceBadge({
    super.key,
    required this.sourceUrl,
    required this.verificationDate,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.accentEmerald.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accentEmerald.withOpacity(0.25), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_outlined, size: 14, color: AppColors.accentEmerald),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label ?? 'Verified Official Source ($verificationDate)',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.accentEmerald,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          if (sourceUrl.isNotEmpty) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: () => UrlHelper.launchURL(context, sourceUrl),
              child: const Icon(Icons.open_in_new, size: 13, color: AppColors.accentEmerald),
            ),
          ],
        ],
      ),
    );
  }
}
