import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

class WCAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double radius;
  final Color? bgColor;
  final bool showBorder;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  const WCAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.radius = 22,
    this.bgColor,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 2,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget child = _buildContent();

    if (showBorder) {
      child = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: borderColor ?? Colors.white,
            width: borderWidth,
          ),
        ),
        child: child,
      );
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: child);
    }
    return child;
  }

  Widget _buildContent() {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bgColor ?? AppColors.khaki,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: imageUrl!,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            placeholder: (_, __) => _placeholder,
            errorWidget: (_, __, ___) => _placeholder,
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bgColor ?? AppColors.camel,
      child: Text(
        (initials ?? '?').toUpperCase(),
        style: AppTypography.titleSm.copyWith(
          color: Colors.white,
          fontSize: radius * 0.6,
        ),
      ),
    );
  }

  Widget get _placeholder => CircleAvatar(
    radius: radius,
    backgroundColor: AppColors.khaki,
    child: Icon(Icons.person, size: radius * 0.9, color: AppColors.camel),
  );
}

/// Overlapping group of avatars (crew row)
class WCAvatarGroup extends StatelessWidget {
  final List<String?> imageUrls;
  final List<String?> initials;
  final double radius;
  final int maxShow;
  final int totalCount;

  const WCAvatarGroup({
    super.key,
    required this.imageUrls,
    required this.initials,
    this.radius = 18,
    this.maxShow = 3,
    this.totalCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final showCount = imageUrls.length.clamp(0, maxShow);
    final overflow = totalCount - showCount;

    return SizedBox(
      height: radius * 2 + 4,
      width: showCount * (radius * 1.5) + (overflow > 0 ? radius * 1.5 : 0),
      child: Stack(
        children: [
          for (var i = 0; i < showCount; i++)
            Positioned(
              left: i * (radius * 1.4),
              child: WCAvatar(
                imageUrl: imageUrls[i],
                initials: initials.length > i ? initials[i] : null,
                radius: radius,
                showBorder: true,
              ),
            ),
          if (overflow > 0)
            Positioned(
              left: showCount * (radius * 1.4),
              child: CircleAvatar(
                radius: radius,
                backgroundColor: AppColors.primary,
                child: Text(
                  '+$overflow',
                  style: AppTypography.bodyXs.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
