import 'package:flutter/material.dart';
import 'package:cse_pathfinder/core/constants/app_constants.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool isVertical;
  final TextStyle? titleStyle;

  const AppLogo({
    super.key,
    this.size = 36,
    this.showText = false,
    this.isVertical = false,
    this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final imageWidget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryLight.withOpacity(0.25),
            blurRadius: size * 0.25,
            spreadRadius: 1,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        AppConstants.appLogoAsset,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: AppColors.primaryDark,
            child: Icon(
              Icons.school_outlined,
              size: size * 0.6,
              color: AppColors.primaryLight,
            ),
          );
        },
      ),
    );

    if (!showText) return imageWidget;

    final textWidget = Column(
      crossAxisAlignment: isVertical ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppConstants.appName,
          style: titleStyle ??
              Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
        ),
        Text(
          AppConstants.appFullName,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10,
                color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
              ),
        ),
      ],
    );

    if (isVertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          imageWidget,
          const SizedBox(height: 12),
          textWidget,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        imageWidget,
        const SizedBox(width: 10),
        textWidget,
      ],
    );
  }
}
