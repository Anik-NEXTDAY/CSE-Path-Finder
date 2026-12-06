import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/url_helper.dart';
import '../../data/models/market_link.dart';

/// Reusable widget showing balanced Pros, Cons/Trade-offs, and clickable
/// live Market View links for both Job Roles and CS Sub-Fields.
class MarketProsConsSection extends StatelessWidget {
  final List<String> pros;
  final List<String> cons;
  final List<MarketLink> marketLinks;
  final bool compact;

  const MarketProsConsSection({
    super.key,
    required this.pros,
    required this.cons,
    required this.marketLinks,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fontSize = compact ? 12.0 : 13.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pros.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 10 : 12),
            decoration: BoxDecoration(
              color: AppColors.accentEmerald.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.accentEmerald.withOpacity(0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.thumb_up_alt_outlined, size: 15, color: AppColors.accentEmerald),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pros — Why People Choose This Path',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: AppColors.accentEmerald,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ...pros.map(
                  (pro) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.check_circle, size: 14, color: AppColors.accentEmerald),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            pro,
                            style: theme.textTheme.bodyMedium?.copyWith(fontSize: fontSize, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (cons.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(compact ? 10 : 12),
            decoration: BoxDecoration(
              color: AppColors.accentAmber.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.accentAmber.withOpacity(0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.accentAmber),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Cons & Reality Checks — Know Before Choosing',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: AppColors.accentAmber,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ...cons.map(
                  (con) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.remove_circle_outline, size: 14, color: AppColors.accentAmber),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            con,
                            style: theme.textTheme.bodyMedium?.copyWith(fontSize: fontSize, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (marketLinks.isNotEmpty) ...[
          Row(
            children: [
              const Icon(Icons.travel_explore, size: 16, color: AppColors.accentCyan),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Live Market View & Salary Sources',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: compact ? 12.5 : 13.5,
                    color: AppColors.accentCyan,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...marketLinks.map(
            (link) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => UrlHelper.launchURL(context, link.url),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(compact ? 10 : 12),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.accentCyan.withOpacity(0.28)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.accentCyan.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.open_in_new, size: 15, color: AppColors.accentCyan),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  link.label,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: compact ? 12 : 13,
                                    color: AppColors.primaryLight,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentCyan.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    link.source,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.accentCyan,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              link.description,
                              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11.5, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
