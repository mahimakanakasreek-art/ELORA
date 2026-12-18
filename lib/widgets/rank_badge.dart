import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_constants.dart';

class RankBadge extends StatelessWidget {
  final String rankName;
  final bool compact;

  const RankBadge({
    super.key,
    required this.rankName,
    this.compact = false,
  });

  String get _baseRank {
    if (rankName.startsWith('Infinite Ascension')) return 'Infinite Ascension';
    return rankName;
  }

  Color get _color => Color(AppConstants.rankColors[_baseRank] ?? 0xFF1B4332);

  String get _emoji {
    switch (_baseRank) {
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
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_emoji, style: TextStyle(fontSize: compact ? 12 : 14)),
          const SizedBox(width: 5),
          Text(
            rankName,
            style: GoogleFonts.raleway(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: _color,
            ),
          ),
        ],
      ),
    );
  }
}
