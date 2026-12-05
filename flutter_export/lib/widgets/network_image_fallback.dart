import 'package:flutter/material.dart';
import '../data/dictionary_data.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class NetworkImageFallback extends StatelessWidget {
  final ImageAssetKey imageKey;
  final String alt;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const NetworkImageFallback({
    super.key,
    required this.imageKey,
    required this.alt,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final url = kImageUrls[imageKey] ?? '';

    final image = Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [AppColors.darkPrimaryContainer, AppColors.darkSecondaryContainer]
                : [AppColors.lightPrimaryContainer, AppColors.lightSecondaryContainer],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sign_language,
              size: 40,
              color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
            ),
            const SizedBox(height: 8),
            Text(
              alt,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSm(
                isDark
                    ? AppColors.darkOnPrimaryContainer
                    : AppColors.lightOnPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}
