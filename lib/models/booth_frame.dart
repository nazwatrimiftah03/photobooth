import 'package:flutter/material.dart';

enum FramePattern { none, dots, stripes, checker, gingham, grid, glyph }

enum FrameBorder { scallop, dashed, double, solid }

class BoothFrame {
  final String label;
  final String emoji;
  final Color bg;
  final Color accent;
  final Color text;
  final Color mat; // warna "bingkai putih" di sekeliling foto
  final FramePattern pattern;
  final Color? patternColor;
  final String glyph; // dipakai kalau pattern == glyph
  final List<String> stickers;
  final FrameBorder border;
  final bool tilt; // foto dimiringkan sedikit

  const BoothFrame({
    required this.label,
    required this.emoji,
    required this.bg,
    required this.accent,
    required this.text,
    this.mat = Colors.white,
    this.pattern = FramePattern.none,
    this.patternColor,
    this.glyph = '',
    this.stickers = const [],
    this.border = FrameBorder.scallop,
    this.tilt = true,
  });

  Color get pc => patternColor ?? accent;

  // ---------- Kategori ----------
  static const categories = ['Semua', 'Lucu', 'Kampus', 'Spesial', 'Simple'];

  static const _school = {
    'Campus Vibes', 'Graduation', 'Toga Pink', 'Teknik Squad', 'Kedokteran',
    'Hukum & Keadilan', 'Ekonomi Bisnis', 'Seni & Desain', 'Musik Fest',
    'Study Squad',
  };

  static const _spesial = {
    'Birthday Party', 'Bestie Forever', 'Merah Putih 17an', 'Lebaran Ceria',
    'Christmas', 'Halloween Boo', 'Y2K Glam', 'Starry Dream', 'Neon Night',
    'Pixel Game',
  };

  static const _simple = {'Classic Polaroid', 'Vintage Film', 'Hitam Putih'};

  /// Selain 3 kelompok di atas, otomatis masuk "Lucu".
  String get category {
    if (_school.contains(label)) return 'school';
    if (_spesial.contains(label)) return 'Spesial';
    if (_simple.contains(label)) return 'Simple';
    return 'Lucu';
  }

  // ---------- Daftar frame ----------
  static const all = <BoothFrame>[
    // ================= LUCU / IMUT =================
    BoothFrame(
      label: 'Pastel Dream', emoji: '🌸',
      bg: Color(0xFFFFE3EC), accent: Color(0xFFFD79A8), text: Color(0xFF5B3A4A),
      pattern: FramePattern.gingham,
      stickers: ['🌸', '🎀', '💖', '✨'],
    ),
    BoothFrame(
      label: 'Strawberry Milk', emoji: '🍓',
      bg: Color(0xFFFFD6E0), accent: Color(0xFFE63950), text: Color(0xFF8A1C2E),
      pattern: FramePattern.gingham,
      stickers: ['🍓', '🥛', '🎀', '🍰'],
    ),
    BoothFrame(
      label: 'Kawaii Bear', emoji: '🐻',
      bg: Color(0xFFF5E1C8), accent: Color(0xFF8B5E3C), text: Color(0xFF5A3A22),
      pattern: FramePattern.dots,
      stickers: ['🐻', '🍯', '🧸', '🤎'],
    ),
    BoothFrame(
      label: 'Bunny Cloud', emoji: '🐰',
      bg: Color(0xFFE8DFFF), accent: Color(0xFF9B8CFF), text: Color(0xFF4B3F8F),
      pattern: FramePattern.glyph, glyph: '☁',
      stickers: ['🐰', '☁️', '🥕', '💜'],
    ),
    BoothFrame(
      label: 'Cherry Blossom', emoji: '🌸',
      bg: Color(0xFFFFEFF3), accent: Color(0xFFF48FB1), text: Color(0xFF8E3B5B),
      pattern: FramePattern.glyph, glyph: '✿',
      stickers: ['🌸', '🌷', '🦋', '💗'],
    ),
    BoothFrame(
      label: 'Matcha Latte', emoji: '🍵',
      bg: Color(0xFFDDF2D1), accent: Color(0xFF6BAA75), text: Color(0xFF2F5D3A),
      pattern: FramePattern.checker, border: FrameBorder.dashed,
      stickers: ['🍵', '🌿', '🍃', '🧋'],
    ),
    BoothFrame(
      label: 'Candy Pop', emoji: '🍭',
      bg: Color(0xFFFFE6F2), accent: Color(0xFFFF5FA2), text: Color(0xFFC2185B),
      pattern: FramePattern.stripes, patternColor: Color(0xFFFF9ECB),
      stickers: ['🍭', '🍬', '🍩', '🧁'],
    ),
    BoothFrame(
      label: 'Cat Cafe', emoji: '🐱',
      bg: Color(0xFFFFE8D6), accent: Color(0xFFFF9F68), text: Color(0xFF7A4529),
      pattern: FramePattern.gingham,
      stickers: ['🐱', '🐾', '☕', '🐟'],
    ),
    BoothFrame(
      label: 'Sunny Day', emoji: '🌻',
      bg: Color(0xFFFFF3B0), accent: Color(0xFFFFB300), text: Color(0xFF7A5200),
      pattern: FramePattern.dots,
      stickers: ['🌻', '🐝', '☀️', '🌼'],
    ),
    BoothFrame(
      label: 'Ocean Bubble', emoji: '🐳',
      bg: Color(0xFFCDEBFF), accent: Color(0xFF3FA9F5), text: Color(0xFF1C4E80),
      pattern: FramePattern.dots,
      stickers: ['🐳', '🫧', '🐚', '🌊'],
    ),
    BoothFrame(
      label: 'Retro Sunset', emoji: '🌅',
      bg: Color(0xFFFFF1D6), accent: Color(0xFFFF7F50), text: Color(0xFF6B3E26),
      pattern: FramePattern.stripes, border: FrameBorder.dashed,
      stickers: ['🌅', '🌴', '🕶️', '🍹'],
    ),
    BoothFrame(
      label: 'Panda Bamboo', emoji: '🐼',
      bg: Color(0xFFEAF6E4), accent: Color(0xFF3D3D3D), text: Color(0xFF2E2E2E),
      pattern: FramePattern.stripes, patternColor: Color(0xFF9CCB8A),
      stickers: ['🐼', '🎋', '🍃', '🤍'],
    ),
    BoothFrame(
      label: 'Froggy Pond', emoji: '🐸',
      bg: Color(0xFFD7F5D0), accent: Color(0xFF43A047), text: Color(0xFF1B5E20),
      pattern: FramePattern.dots, border: FrameBorder.dashed,
      stickers: ['🐸', '🪷', '🫧', '🍀'],
    ),
    BoothFrame(
      label: 'Ducky Splash', emoji: '🐥',
      bg: Color(0xFFFFF7C2), accent: Color(0xFFFFC107), text: Color(0xFF8A6100),
      pattern: FramePattern.dots,
      stickers: ['🐥', '🛁', '🫧', '🌼'],
    ),
    BoothFrame(
      label: 'Penguin Ice', emoji: '🐧',
      bg: Color(0xFFDDF3FF), accent: Color(0xFF4FC3F7), text: Color(0xFF0D47A1),
      pattern: FramePattern.glyph, glyph: '❄', border: FrameBorder.double,
      stickers: ['🐧', '❄️', '🧊', '⛄'],
    ),
    BoothFrame(
      label: 'Boba Time', emoji: '🧋',
      bg: Color(0xFFF3E0D0), accent: Color(0xFF8D5B3A), text: Color(0xFF5D3A24),
      pattern: FramePattern.dots, patternColor: Color(0xFF6B4226),
      stickers: ['🧋', '🍮', '🤎', '🥤'],
    ),
    BoothFrame(
      label: 'Ice Cream Day', emoji: '🍦',
      bg: Color(0xFFFFEAF4), accent: Color(0xFFFF8CC6), text: Color(0xFFB0306E),
      pattern: FramePattern.stripes, patternColor: Color(0xFFBDE8FF),
      stickers: ['🍦', '🍧', '🍨', '🍒'],
    ),
    BoothFrame(
      label: 'Cupcake Party', emoji: '🧁',
      bg: Color(0xFFFFE0EC), accent: Color(0xFFF06292), text: Color(0xFF880E4F),
      pattern: FramePattern.gingham,
      stickers: ['🧁', '🍰', '🎂', '🍓'],
    ),
    BoothFrame(
      label: 'Pizza Night', emoji: '🍕',
      bg: Color(0xFFFFEDC2), accent: Color(0xFFE53935), text: Color(0xFF7F1D1D),
      pattern: FramePattern.checker, patternColor: Color(0xFFFF8A65),
      border: FrameBorder.dashed,
      stickers: ['🍕', '🧀', '🍅', '🌶️'],
    ),
    BoothFrame(
      label: 'Unicorn Magic', emoji: '🦄',
      bg: Color(0xFFF3E5FF), accent: Color(0xFFBA68C8), text: Color(0xFF6A1B9A),
      pattern: FramePattern.glyph, glyph: '✦', patternColor: Color(0xFFFFA6D5),
      stickers: ['🦄', '🌈', '✨', '💜'],
    ),
    BoothFrame(
      label: 'Rainbow Joy', emoji: '🌈',
      bg: Color(0xFFFFFDE7), accent: Color(0xFFFF7043), text: Color(0xFF5E35B1),
      pattern: FramePattern.stripes, patternColor: Color(0xFF81D4FA),
      stickers: ['🌈', '☁️', '⭐', '💛'],
    ),
    BoothFrame(
      label: 'Heart Love', emoji: '💖',
      bg: Color(0xFFFFE0E6), accent: Color(0xFFE91E63), text: Color(0xFF880E4F),
      pattern: FramePattern.glyph, glyph: '♥',
      stickers: ['💖', '💌', '🌹', '💕'],
    ),
    BoothFrame(
      label: 'Sakura Spring', emoji: '🌷',
      bg: Color(0xFFFFF0F5), accent: Color(0xFFEC7FA9), text: Color(0xFF9C2F63),
      pattern: FramePattern.glyph, glyph: '❀', border: FrameBorder.dashed,
      stickers: ['🌷', '🌸', '🐝', '🌱'],
    ),
    BoothFrame(
      label: 'Lavender Haze', emoji: '💜',
      bg: Color(0xFFEDE7FF), accent: Color(0xFF7E57C2), text: Color(0xFF4527A0),
      pattern: FramePattern.gingham,
      stickers: ['💜', '🪻', '🦋', '✨'],
    ),
    BoothFrame(
      label: 'Peach Fuzz', emoji: '🍑',
      bg: Color(0xFFFFE5D0), accent: Color(0xFFFF8A65), text: Color(0xFF8A3B20),
      pattern: FramePattern.dots,
      stickers: ['🍑', '🍊', '🧡', '🌤️'],
    ),
    BoothFrame(
      label: 'Mint Fresh', emoji: '🌿',
      bg: Color(0xFFD9FBEF), accent: Color(0xFF26A69A), text: Color(0xFF00695C),
      pattern: FramePattern.stripes, patternColor: Color(0xFF80CBC4),
      stickers: ['🌿', '🍃', '🥒', '💚'],
    ),

    // ================= KAMPUS / WISUDA =================
    BoothFrame(
      label: 'Campus Vibes', emoji: '🎒',
      bg: Color(0xFF6C5CE7), accent: Color(0xFFFFEAA7), text: Colors.white,
      pattern: FramePattern.dots,
      stickers: ['🎒', '📚', '✏️', '🎓'],
    ),
    BoothFrame(
      label: 'Graduation', emoji: '🎓',
      bg: Color(0xFF1B2A49), accent: Color(0xFFF9C74F), text: Color(0xFFF9C74F),
      mat: Color(0xFFFFF8E1),
      pattern: FramePattern.glyph, glyph: '★', border: FrameBorder.double,
      stickers: ['🎓', '📜', '🏅', '⭐'],
    ),
    BoothFrame(
      label: 'Toga Pink', emoji: '🎓',
      bg: Color(0xFFFFD9E8), accent: Color(0xFFD81B60), text: Color(0xFF880E4F),
      mat: Color(0xFFFFF6FA),
      pattern: FramePattern.glyph, glyph: '★',
      stickers: ['🎓', '🌸', '📜', '💐'],
    ),
    BoothFrame(
      label: 'Teknik Squad', emoji: '⚙️',
      bg: Color(0xFFE3EAF2), accent: Color(0xFF1565C0), text: Color(0xFF0D3C7A),
      pattern: FramePattern.grid, patternColor: Color(0xFF64B5F6),
      border: FrameBorder.double,
      stickers: ['⚙️', '💻', '🔧', '🚀'],
    ),
    BoothFrame(
      label: 'Kedokteran', emoji: '🩺',
      bg: Color(0xFFE6F7F5), accent: Color(0xFF00897B), text: Color(0xFF004D40),
      pattern: FramePattern.glyph, glyph: '✚',
      stickers: ['🩺', '💊', '🧬', '❤️'],
    ),
    BoothFrame(
      label: 'Hukum & Keadilan', emoji: '⚖️',
      bg: Color(0xFF2B2438), accent: Color(0xFFD4AF37), text: Color(0xFFF2DC8F),
      mat: Color(0xFFFFF8E1),
      pattern: FramePattern.stripes, patternColor: Color(0xFF4A3F63),
      border: FrameBorder.double,
      stickers: ['⚖️', '📚', '🏛️', '🖋️'],
    ),
    BoothFrame(
      label: 'Ekonomi Bisnis', emoji: '📈',
      bg: Color(0xFFE8F5E9), accent: Color(0xFF2E7D32), text: Color(0xFF1B5E20),
      pattern: FramePattern.grid, patternColor: Color(0xFF81C784),
      stickers: ['📈', '💰', '📊', '💼'],
    ),
    BoothFrame(
      label: 'Seni & Desain', emoji: '🎨',
      bg: Color(0xFFFFF3E0), accent: Color(0xFFFF6F00), text: Color(0xFF6D3A00),
      pattern: FramePattern.dots, patternColor: Color(0xFF7C4DFF),
      stickers: ['🎨', '🖌️', '✏️', '🌈'],
    ),
    BoothFrame(
      label: 'Musik Fest', emoji: '🎸',
      bg: Color(0xFF1F1B3A), accent: Color(0xFFFF4081), text: Color(0xFFFFFFFF),
      mat: Color(0xFF2D2760),
      pattern: FramePattern.glyph, glyph: '♪', patternColor: Color(0xFFFF80AB),
      border: FrameBorder.double,
      stickers: ['🎸', '🎤', '🎧', '🎶'],
    ),
    BoothFrame(
      label: 'Study Squad', emoji: '📚',
      bg: Color(0xFFFFF8E1), accent: Color(0xFF6D4C41), text: Color(0xFF4E342E),
      pattern: FramePattern.grid, patternColor: Color(0xFFFFCC80),
      border: FrameBorder.dashed,
      stickers: ['📚', '☕', '📝', '💡'],
    ),

    // ================= MOMEN SPESIAL =================
    BoothFrame(
      label: 'Birthday Party', emoji: '🎂',
      bg: Color(0xFFFFF1F8), accent: Color(0xFFFF4DA6), text: Color(0xFFB0006B),
      pattern: FramePattern.glyph, glyph: '●', patternColor: Color(0xFFFFB74D),
      stickers: ['🎂', '🎈', '🎁', '🎉'],
    ),
    BoothFrame(
      label: 'Bestie Forever', emoji: '👯',
      bg: Color(0xFFFFE9F3), accent: Color(0xFFAB47BC), text: Color(0xFF6A1B9A),
      pattern: FramePattern.glyph, glyph: '♡',
      stickers: ['👯', '💞', '🫶', '✨'],
    ),
    BoothFrame(
      label: 'Merah Putih 17an', emoji: '🇮🇩',
      bg: Color(0xFFFFFFFF), accent: Color(0xFFD32F2F), text: Color(0xFFB71C1C),
      mat: Color(0xFFFFF5F5),
      pattern: FramePattern.stripes, patternColor: Color(0xFFEF5350),
      border: FrameBorder.double,
      stickers: ['🇮🇩', '🦅', '🎉', '❤️'],
    ),
    BoothFrame(
      label: 'Lebaran Ceria', emoji: '🌙',
      bg: Color(0xFF0F5C4A), accent: Color(0xFFFFD54F), text: Color(0xFFFFF2B8),
      mat: Color(0xFFFFFBEA),
      pattern: FramePattern.glyph, glyph: '✦',
      border: FrameBorder.double,
      stickers: ['🌙', '🕌', '⭐', '🏮'],
    ),
    BoothFrame(
      label: 'Christmas', emoji: '🎄',
      bg: Color(0xFF1B5E20), accent: Color(0xFFFFCDD2), text: Color(0xFFFFFFFF),
      mat: Color(0xFFFFFFFF),
      pattern: FramePattern.glyph, glyph: '❄',
      stickers: ['🎄', '🎅', '🎁', '⛄'],
    ),
    BoothFrame(
      label: 'Halloween Boo', emoji: '🎃',
      bg: Color(0xFF2A1A3D), accent: Color(0xFFFF9800), text: Color(0xFFFFB74D),
      mat: Color(0xFF3F2A5C),
      pattern: FramePattern.dots, patternColor: Color(0xFFFF9800),
      border: FrameBorder.dashed,
      stickers: ['🎃', '👻', '🦇', '🕸️'],
    ),
    BoothFrame(
      label: 'Y2K Glam', emoji: '💿',
      bg: Color(0xFFFFD1F0), accent: Color(0xFF29B6F6), text: Color(0xFF8E24AA),
      pattern: FramePattern.glyph, glyph: '✧', patternColor: Color(0xFF8E24AA),
      border: FrameBorder.double,
      stickers: ['💿', '🦋', '⭐', '💖'],
    ),
    BoothFrame(
      label: 'Starry Dream', emoji: '⭐',
      bg: Color(0xFF241B4B), accent: Color(0xFFFFD86B), text: Color(0xFFFFE9A8),
      mat: Color(0xFF3A2F6B),
      pattern: FramePattern.glyph, glyph: '✦', border: FrameBorder.double,
      stickers: ['🌙', '⭐', '✨', '🪐'],
    ),
    BoothFrame(
      label: 'Neon Night', emoji: '⚡',
      bg: Color(0xFF0B0F2B), accent: Color(0xFF00F5D4), text: Colors.white,
      mat: Color(0xFF1A1F4D),
      pattern: FramePattern.grid, border: FrameBorder.double,
      stickers: ['⚡', '✨', '🌙', '💫'],
    ),
    BoothFrame(
      label: 'Pixel Game', emoji: '🎮',
      bg: Color(0xFF12211A), accent: Color(0xFF39FF14), text: Color(0xFF39FF14),
      mat: Color(0xFF0E1A14),
      pattern: FramePattern.checker, patternColor: Color(0xFF2E6B45),
      border: FrameBorder.double,
      stickers: ['🎮', '👾', '🕹️', '⭐'],
    ),

    // ================= SIMPLE =================
    BoothFrame(
      label: 'Classic Polaroid', emoji: '📷',
      bg: Color(0xFFF1EFEA), accent: Color(0xFF2D3436), text: Color(0xFF2D3436),
      border: FrameBorder.solid, tilt: false,
    ),
    BoothFrame(
      label: 'Vintage Film', emoji: '🎞️',
      bg: Color(0xFF2B2B2B), accent: Color(0xFFE0C097), text: Color(0xFFE0C097),
      mat: Color(0xFFF1E6D0),
      pattern: FramePattern.none, border: FrameBorder.solid, tilt: false,
      stickers: ['🎞️', '📽️', '🎬', '📸'],
    ),
    BoothFrame(
      label: 'Hitam Putih', emoji: '🖤',
      bg: Color(0xFFFFFFFF), accent: Color(0xFF111111), text: Color(0xFF111111),
      mat: Color(0xFFFFFFFF),
      pattern: FramePattern.checker, patternColor: Color(0xFF111111),
      border: FrameBorder.double, tilt: false,
      stickers: ['🖤', '🤍', '✖️', '⭐'],
    ),
  ];
}