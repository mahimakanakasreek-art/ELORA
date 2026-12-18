import 'package:flutter/material.dart';

class AvatarPreset {
  final String id;
  final String label;
  final String group; // 'Set A' (7 styles) / 'Set B' (7 styles) — inclusive, anyone can pick any
  final String styleTag;
  final Map<String, String> defaultConfig;

  const AvatarPreset({
    required this.id,
    required this.label,
    required this.group,
    required this.styleTag,
    required this.defaultConfig,
  });
}

class AvatarCatalog {
  AvatarCatalog._();

  static const Map<String, Color> skinTones = {
    'fair': Color(0xFFF7D7C4),
    'light': Color(0xFFEEC5A9),
    'medium': Color(0xFFD69F7E),
    'olive': Color(0xFFC28E68),
    'tan': Color(0xFFA66E4E),
    'deep': Color(0xFF70452E),
  };

  static const Map<String, Color> hairColors = {
    'espresso': Color(0xFF2B1E1A),
    'chestnut': Color(0xFF5D3A29),
    'auburn': Color(0xFF8D4024),
    'blonde': Color(0xFFD6B26B),
    'silver': Color(0xFFAEB6BF),
    'sage': Color(0xFF5B7B56),
  };

  static const Map<String, Color> outfitColors = {
    'casual': Color(0xFF7D9B76),
    'sporty': Color(0xFF2D6A4F),
    'formal': Color(0xFF1B4332),
    'streetwear': Color(0xFF795548),
    'minimal': Color(0xFF636E72),
    'plum': Color(0xFF6B4E71),
  };

  static const Map<String, Color> bgColors = {
    'sage': Color(0xFFD8E8D3),
    'ivory': Color(0xFFF0EBE3),
    'forest': Color(0xFFB7C9B0),
    'sky': Color(0xFFD3E1EC),
    'lavender': Color(0xFFE5DCF0),
    'rose': Color(0xFFF0D9D5),
  };

  /// 14 inclusive illustrated presets: 7 male-inspired + 7 female-inspired silhouettes across 7 themes
  static const List<AvatarPreset> presets = [
    // 7 Male-inspired presets
    AvatarPreset(
      id: 'avatar_1',
      label: 'Casual Sage',
      group: 'Classic A',
      styleTag: 'Casual',
      defaultConfig: {'skinTone': 'medium', 'hairStyle': 'shortFade', 'hairColor': 'espresso', 'outfit': 'casual', 'glasses': 'none', 'cap': 'none', 'headphones': 'none', 'accessory': 'none', 'background': 'sage'},
    ),
    AvatarPreset(
      id: 'avatar_2',
      label: 'Sporty Runner',
      group: 'Classic A',
      styleTag: 'Sporty',
      defaultConfig: {'skinTone': 'olive', 'hairStyle': 'crew', 'hairColor': 'chestnut', 'outfit': 'sporty', 'glasses': 'none', 'cap': 'cap', 'headphones': 'none', 'accessory': 'none', 'background': 'sky'},
    ),
    AvatarPreset(
      id: 'avatar_3',
      label: 'Formal Tailored',
      group: 'Classic A',
      styleTag: 'Formal',
      defaultConfig: {'skinTone': 'light', 'hairStyle': 'parted', 'hairColor': 'espresso', 'outfit': 'formal', 'glasses': 'none', 'cap': 'none', 'headphones': 'none', 'accessory': 'tie', 'background': 'ivory'},
    ),
    AvatarPreset(
      id: 'avatar_4',
      label: 'Streetwear Cap',
      group: 'Classic A',
      styleTag: 'Streetwear',
      defaultConfig: {'skinTone': 'tan', 'hairStyle': 'curlyTop', 'hairColor': 'espresso', 'outfit': 'streetwear', 'glasses': 'none', 'cap': 'beanie', 'headphones': 'none', 'accessory': 'none', 'background': 'rose'},
    ),
    AvatarPreset(
      id: 'avatar_5',
      label: 'Scholarly',
      group: 'Classic A',
      styleTag: 'Intellectual',
      defaultConfig: {'skinTone': 'fair', 'hairStyle': 'parted', 'hairColor': 'chestnut', 'outfit': 'minimal', 'glasses': 'round', 'cap': 'none', 'headphones': 'none', 'accessory': 'none', 'background': 'forest'},
    ),
    AvatarPreset(
      id: 'avatar_6',
      label: 'Minimalist',
      group: 'Classic A',
      styleTag: 'Minimal',
      defaultConfig: {'skinTone': 'deep', 'hairStyle': 'crew', 'hairColor': 'espresso', 'outfit': 'minimal', 'glasses': 'none', 'cap': 'none', 'headphones': 'none', 'accessory': 'none', 'background': 'ivory'},
    ),
    AvatarPreset(
      id: 'avatar_7',
      label: 'Urban Audio',
      group: 'Classic A',
      styleTag: 'Urban',
      defaultConfig: {'skinTone': 'medium', 'hairStyle': 'shortFade', 'hairColor': 'espresso', 'outfit': 'sporty', 'glasses': 'none', 'cap': 'none', 'headphones': 'overEar', 'accessory': 'none', 'background': 'lavender'},
    ),
    // 7 Female-inspired presets
    AvatarPreset(
      id: 'avatar_8',
      label: 'Casual Meadow',
      group: 'Classic B',
      styleTag: 'Casual',
      defaultConfig: {'skinTone': 'light', 'hairStyle': 'longWave', 'hairColor': 'chestnut', 'outfit': 'casual', 'glasses': 'none', 'cap': 'none', 'headphones': 'none', 'accessory': 'leafPin', 'background': 'sage'},
    ),
    AvatarPreset(
      id: 'avatar_9',
      label: 'Sporty Ponytail',
      group: 'Classic B',
      styleTag: 'Sporty',
      defaultConfig: {'skinTone': 'tan', 'hairStyle': 'ponytail', 'hairColor': 'espresso', 'outfit': 'sporty', 'glasses': 'none', 'cap': 'cap', 'headphones': 'none', 'accessory': 'none', 'background': 'sky'},
    ),
    AvatarPreset(
      id: 'avatar_10',
      label: 'Formal Grace',
      group: 'Classic B',
      styleTag: 'Formal',
      defaultConfig: {'skinTone': 'fair', 'hairStyle': 'sleekBob', 'hairColor': 'auburn', 'outfit': 'formal', 'glasses': 'none', 'cap': 'none', 'headphones': 'none', 'accessory': 'pearl', 'background': 'ivory'},
    ),
    AvatarPreset(
      id: 'avatar_11',
      label: 'Streetwear Vibe',
      group: 'Classic B',
      styleTag: 'Streetwear',
      defaultConfig: {'skinTone': 'deep', 'hairStyle': 'curlyCrown', 'hairColor': 'espresso', 'outfit': 'streetwear', 'glasses': 'none', 'cap': 'beanie', 'headphones': 'none', 'accessory': 'none', 'background': 'rose'},
    ),
    AvatarPreset(
      id: 'avatar_12',
      label: 'Thinker Glasses',
      group: 'Classic B',
      styleTag: 'Intellectual',
      defaultConfig: {'skinTone': 'olive', 'hairStyle': 'bun', 'hairColor': 'espresso', 'outfit': 'plum', 'glasses': 'square', 'cap': 'none', 'headphones': 'none', 'accessory': 'none', 'background': 'lavender'},
    ),
    AvatarPreset(
      id: 'avatar_13',
      label: 'Minimal Serenity',
      group: 'Classic B',
      styleTag: 'Minimal',
      defaultConfig: {'skinTone': 'fair', 'hairStyle': 'sleekBob', 'hairColor': 'blonde', 'outfit': 'minimal', 'glasses': 'none', 'cap': 'none', 'headphones': 'none', 'accessory': 'none', 'background': 'forest'},
    ),
    AvatarPreset(
      id: 'avatar_14',
      label: 'Urban Beats',
      group: 'Classic B',
      styleTag: 'Urban',
      defaultConfig: {'skinTone': 'medium', 'hairStyle': 'longWave', 'hairColor': 'espresso', 'outfit': 'casual', 'glasses': 'none', 'cap': 'none', 'headphones': 'overEar', 'accessory': 'none', 'background': 'sage'},
    ),
  ];

  static AvatarPreset byId(String id) {
    return presets.firstWhere(
      (p) => p.id == id,
      orElse: () => presets.first,
    );
  }
}

class IllustratedAvatarWidget extends StatelessWidget {
  final String avatarId;
  final Map<String, String> config;
  final double size;

  const IllustratedAvatarWidget({
    super.key,
    required this.avatarId,
    required this.config,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    final preset = AvatarCatalog.byId(avatarId);
    final merged = {...preset.defaultConfig, ...config};
    final bgColor =
        AvatarCatalog.bgColors[merged['background']] ?? const Color(0xFFD8E8D3);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.25),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: CustomPaint(
          size: Size(size, size),
          painter: _AvatarPainter(merged),
        ),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  final Map<String, String> cfg;
  _AvatarPainter(this.cfg);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final skin = AvatarCatalog.skinTones[cfg['skinTone']] ?? const Color(0xFFD69F7E);
    final hair = AvatarCatalog.hairColors[cfg['hairColor']] ?? const Color(0xFF2B1E1A);
    final outfit = AvatarCatalog.outfitColors[cfg['outfit']] ?? const Color(0xFF7D9B76);

    final skinPaint = Paint()..color = skin;
    final hairPaint = Paint()..color = hair;
    final outfitPaint = Paint()..color = outfit;

    // Back long hair layer if applicable
    final hairStyle = cfg['hairStyle'] ?? 'shortFade';
    if (hairStyle == 'longWave' || hairStyle == 'sleekBob') {
      final backRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.56),
          width: w * 0.52,
          height: hairStyle == 'longWave' ? h * 0.58 : h * 0.42,
        ),
        Radius.circular(w * 0.25),
      );
      canvas.drawRRect(backRect, hairPaint);
    } else if (hairStyle == 'ponytail') {
      canvas.drawCircle(Offset(cx + w * 0.16, h * 0.36), w * 0.12, hairPaint);
    } else if (hairStyle == 'bun') {
      canvas.drawCircle(Offset(cx, h * 0.16), w * 0.11, hairPaint);
    }

    // Shoulders / Outfit
    final bodyPath = Path()
      ..moveTo(cx - w * 0.34, h)
      ..quadraticBezierTo(cx - w * 0.30, h * 0.68, cx, h * 0.68)
      ..quadraticBezierTo(cx + w * 0.30, h * 0.68, cx + w * 0.34, h)
      ..close();
    canvas.drawPath(bodyPath, outfitPaint);

    // Formal tie/collar detail
    if (cfg['accessory'] == 'tie') {
      canvas.drawPath(
        Path()
          ..moveTo(cx - w * 0.04, h * 0.72)
          ..lineTo(cx + w * 0.04, h * 0.72)
          ..lineTo(cx, h * 0.92)
          ..close(),
        Paint()..color = Colors.white.withOpacity(0.85),
      );
    }

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.65),
          width: w * 0.16,
          height: h * 0.14,
        ),
        const Radius.circular(6),
      ),
      skinPaint,
    );

    // Face
    final headRadius = w * 0.21;
    final headCenter = Offset(cx, h * 0.44);
    canvas.drawCircle(headCenter, headRadius, skinPaint);

    // Subtle cheek warmth
    final cheekPaint = Paint()..color = const Color(0xFFE07A5F).withOpacity(0.16);
    canvas.drawCircle(Offset(cx - w * 0.1, h * 0.49), w * 0.04, cheekPaint);
    canvas.drawCircle(Offset(cx + w * 0.1, h * 0.49), w * 0.04, cheekPaint);

    // Eyes & gentle smile
    final eyePaint = Paint()..color = const Color(0xFF232323);
    canvas.drawCircle(Offset(cx - w * 0.075, h * 0.44), w * 0.022, eyePaint);
    canvas.drawCircle(Offset(cx + w * 0.075, h * 0.44), w * 0.022, eyePaint);

    final smilePaint = Paint()
      ..color = const Color(0xFF4A352A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.022).clamp(1.2, 2.5)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.50),
        width: w * 0.12,
        height: h * 0.07,
      ),
      0.2,
      2.74,
      false,
      smilePaint,
    );

    // Hair crown
    if (hairStyle == 'curlyTop' || hairStyle == 'curlyCrown') {
      for (final dx in [-0.14, -0.07, 0.0, 0.07, 0.14]) {
        canvas.drawCircle(
          Offset(cx + w * dx, h * 0.25),
          w * 0.08,
          hairPaint,
        );
      }
    } else {
      final topHair = Path()
        ..addArc(
          Rect.fromCircle(center: headCenter, radius: headRadius * 1.04),
          3.05,
          3.3,
        )
        ..close();
      canvas.drawPath(topHair, hairPaint);
    }

    // Headphones
    if (cfg['headphones'] == 'overEar') {
      final hpPaint = Paint()
        ..color = const Color(0xFF1B4332)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.045).clamp(2.0, 4.5);
      canvas.drawArc(
        Rect.fromCircle(center: headCenter, radius: headRadius * 1.15),
        3.2,
        3.0,
        false,
        hpPaint,
      );
      final cupPaint = Paint()..color = const Color(0xFF1B4332);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx - headRadius * 1.1, h * 0.44), width: w * 0.08, height: h * 0.14),
          const Radius.circular(6),
        ),
        cupPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx + headRadius * 1.1, h * 0.44), width: w * 0.08, height: h * 0.14),
          const Radius.circular(6),
        ),
        cupPaint,
      );
    }

    // Cap / Beanie
    if (cfg['cap'] == 'cap' || cfg['cap'] == 'beanie') {
      final capColor = cfg['cap'] == 'cap'
          ? const Color(0xFF2D6A4F)
          : const Color(0xFF795548);
      final capPaint = Paint()..color = capColor;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, h * 0.30), radius: headRadius * 1.02),
        3.14,
        3.14,
        true,
        capPaint,
      );
      if (cfg['cap'] == 'cap') {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - w * 0.04, h * 0.28, w * 0.28, h * 0.045),
            const Radius.circular(4),
          ),
          capPaint,
        );
      }
    }

    // Glasses
    final glasses = cfg['glasses'] ?? 'none';
    if (glasses == 'round' || glasses == 'square') {
      final gPaint = Paint()
        ..color = const Color(0xFF2D3436)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.022).clamp(1.2, 2.2);
      if (glasses == 'round') {
        canvas.drawCircle(Offset(cx - w * 0.075, h * 0.44), w * 0.055, gPaint);
        canvas.drawCircle(Offset(cx + w * 0.075, h * 0.44), w * 0.055, gPaint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx - w * 0.075, h * 0.44), width: w * 0.11, height: w * 0.085),
            const Radius.circular(3),
          ),
          gPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx + w * 0.075, h * 0.44), width: w * 0.11, height: w * 0.085),
            const Radius.circular(3),
          ),
          gPaint,
        );
      }
      canvas.drawLine(
        Offset(cx - w * 0.02, h * 0.44),
        Offset(cx + w * 0.02, h * 0.44),
        gPaint,
      );
    }

    // Accessories
    if (cfg['accessory'] == 'leafPin') {
      canvas.drawCircle(
        Offset(cx + w * 0.16, h * 0.27),
        w * 0.04,
        Paint()..color = const Color(0xFF7D9B76),
      );
    } else if (cfg['accessory'] == 'pearl') {
      canvas.drawCircle(
        Offset(cx - w * 0.2, h * 0.48),
        w * 0.022,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(cx + w * 0.2, h * 0.48),
        w * 0.022,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter oldDelegate) => true;
}
