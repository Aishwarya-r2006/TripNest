import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class ParticipantAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color? backgroundColor;
  final bool showBorder;

  const ParticipantAvatar({
    super.key,
    required this.name,
    this.size = 36,
    this.backgroundColor,
    this.showBorder = false,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  Color _getColor() {
    final colors = [
      AppConstants.primaryPurple,
      AppConstants.accentPink,
      AppConstants.accentOrange,
      AppConstants.infoBlue,
      AppConstants.successGreen,
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF06B6D4),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? _getColor(),
        shape: BoxShape.circle,
        border: showBorder
            ? Border.all(color: Colors.white, width: 2.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: (_getColor()).withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.38,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class AvatarStack extends StatelessWidget {
  final List<String> names;
  final double avatarSize;
  final double overlap;
  final int maxDisplay;

  const AvatarStack({
    super.key,
    required this.names,
    this.avatarSize = 32,
    this.overlap = 10,
    this.maxDisplay = 4,
  });

  @override
  Widget build(BuildContext context) {
    final displayNames = names.take(maxDisplay).toList();
    final remaining = names.length - maxDisplay;

    return SizedBox(
      height: avatarSize,
      width: avatarSize + (displayNames.length - 1) * (avatarSize - overlap) + (remaining > 0 ? avatarSize - overlap : 0),
      child: Stack(
        children: [
          ...displayNames.asMap().entries.map((entry) {
            return Positioned(
              left: entry.key * (avatarSize - overlap),
              child: ParticipantAvatar(
                name: entry.value,
                size: avatarSize,
                showBorder: true,
              ),
            );
          }),
          if (remaining > 0)
            Positioned(
              left: displayNames.length * (avatarSize - overlap),
              child: Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  color: AppConstants.surfaceGrey,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: Center(
                  child: Text(
                    '+$remaining',
                    style: TextStyle(
                      color: AppConstants.textSecondary,
                      fontSize: avatarSize * 0.32,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
