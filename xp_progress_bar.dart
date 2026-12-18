import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

class XpProgressBar extends StatelessWidget {
  final UserModel user;
  const XpProgressBar({super.key, required this.user});

  Color get _rankColor =>
      Color(AppConstants.rankColors[user.baseRankName] ?? 0xFF7D9B76);

  String get _rankEmoji {
    switch (user.baseRankName) {
      case 'Bronze':
        return '🥉';
      case 'Silver':
        return '🥈';
      case 'Gold':
        return '🥇';
      case 'Platinum':
        return '💿';
      case 'Diamond':
        return '💎';
      case 'Emerald':
        return '🟢';
      case 'Ruby':
        return '🔴';
      case 'Sapphire':
        return '🔵';
      case 'Obsidian':
        return '⬛';
      case 'Mythic':
        return '✨';
      case 'Infinite Ascension':
        return '🌌';
      default:
        return '⭐';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final progress = user.xpNeeded > 0
        ? (user.xpProgress / user.xpNeeded).clamp(0.0, 1.0)
        : 1.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outline.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _rankColor.withOpacity(0.15),
              border: Border.all(color: _rankColor.withOpacity(0.6), width: 1.5),
            ),
            child: Center(
              child: Text(_rankEmoji, style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        user.rankName,
                        style: GoogleFonts.raleway(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _rankColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      'Lv. ${user.level}  •  ${user.xp} XP',
                      style: GoogleFonts.lato(
                        fontSize: 12,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: colorScheme.primary.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(_rankColor),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${user.xpProgress} / ${user.xpNeeded} XP to Lv. ${user.level + 1} • Next rank: ${user.nextRankName}',
                  style: GoogleFonts.lato(
                    fontSize: 11,
                    color: colorScheme.onSurface.withOpacity(0.5),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
