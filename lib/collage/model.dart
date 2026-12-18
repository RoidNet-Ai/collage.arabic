import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'crop.dart';
import 'templates.dart';

/// The shape of the saved picture. Only the collage area is shaped; a caption
/// adds a band underneath, so the file grows taller rather than squeezing the
/// photos.
enum CollageShape { square, portrait, post, story, tall, wide, landscape }

extension CollageShapeInfo on CollageShape {
  /// Width divided by height.
  double get aspect => switch (this) {
    CollageShape.square => 1,
    CollageShape.portrait => 4 / 5,
    CollageShape.post => 3 / 4,
    CollageShape.story => 9 / 16,
    CollageShape.tall => 2 / 3,
    CollageShape.wide => 16 / 9,
    CollageShape.landscape => 4 / 3,
  };
}

/// The ratio a shape is called by, shown on the picker so nobody has to read a
/// shape name to know what they are choosing.
extension CollageShapeRatio on CollageShape {
  String get ratio => switch (this) {
    CollageShape.square => '1:1',
    CollageShape.portrait => '4:5',
    CollageShape.post => '3:4',
    CollageShape.story => '9:16',
    CollageShape.tall => '2:3',
    CollageShape.wide => '16:9',
    CollageShape.landscape => '4:3',
  };
}

/// A caption face. Four are free, four come with Pro: Arabic display faces are
/// the point of this app, so the free half is readable type (a sans, a naskh,
/// a modern sans and a kufi) rather than a single placeholder font.
class CaptionFont {
  const CaptionFont(this.id, this.family, {this.pro = false});

  final String id;
  final String family;
  final bool pro;

  static const all = <CaptionFont>[
    CaptionFont('almarai', 'Almarai'),
    CaptionFont('amiri', 'Amiri'),
    CaptionFont('cairo', 'Cairo'),
    CaptionFont('reemkufi', 'ReemKufi'),
    CaptionFont('tajawal', 'Tajawal', pro: true),
    CaptionFont('aref', 'ArefRuqaa', pro: true),
    CaptionFont('rakkas', 'Rakkas', pro: true),
    CaptionFont('messiri', 'ElMessiri', pro: true),
  ];

  static CaptionFont byId(String id) =>
      all.firstWhere((f) => f.id == id, orElse: () => all.first);
}

/// The background palette. The first ten are free; the rest are part of Pro,
/// because a collage studio is mostly a matter of paper.
const freeBackgrounds = <Color>[
  Color(0xFFFBF4EA),
  Color(0xFFFFFFFF),
  Color(0xFF241A14),
  Color(0xFFEDE6DC),
  Color(0xFFE8C7BE),
  Color(0xFFCBD8C7),
  Color(0xFFF1E4C9),
  Color(0xFFDCE4EC),
  Color(0xFFE9DCE8),
  Color(0xFFE2E6D6),
];

const proBackgrounds = <Color>[
  Color(0xFFF3D9A4),
  Color(0xFFB7C9E2),
  Color(0xFFE5B8C7),
  Color(0xFF9FB6A3),
  Color(0xFF6E5B4A),
  Color(0xFF3E4C59),
  Color(0xFFD4A373),
  Color(0xFF2F3E46),
  Color(0xFF8C5E3C),
  Color(0xFF4A5D6B),
  Color(0xFF6B4F6B),
  Color(0xFF3F5145),
];

const captionColours = <Color>[
  Color(0xFF241A14),
  Color(0xFFFFFFFF),
  Color(0xFF8A3A2E),
  Color(0xFFD9903F),
  Color(0xFF3E5C4B),
  Color(0xFF7A3E6D),
  Color(0xFF1F5C73),
  Color(0xFFC2185B),
];

/// A two-colour gradient background, drawn by the painter so it exports at
/// full quality like everything else. Six are free, six are Pro.
class CollageGradient {
  const CollageGradient(this.id, this.from, this.to, {this.pro = false});
  final String id;
  final Color from;
  final Color to;
  final bool pro;

  static const all = <CollageGradient>[
    CollageGradient('sunset', Color(0xFFF7D9A8), Color(0xFFC4643F)),
    CollageGradient('rose', Color(0xFFF9E3E0), Color(0xFFE5A9B8)),
    CollageGradient('sky', Color(0xFFDCEFF7), Color(0xFF9FC6E8)),
    CollageGradient('sea', Color(0xFFCDE8DF), Color(0xFF3E7C6B)),
    CollageGradient('peach', Color(0xFFFBEEDD), Color(0xFFF2C49B)),
    CollageGradient('sand', Color(0xFFF7EFD8), Color(0xFFD9B878)),
    CollageGradient('night', Color(0xFF2F3E46), Color(0xFF141E24), pro: true),
    CollageGradient('violet', Color(0xFFE3D7F7), Color(0xFF8E6CC8), pro: true),
    CollageGradient('mint', Color(0xFFE2F4E4), Color(0xFF8FCB9B), pro: true),
    CollageGradient('berry', Color(0xFFF7D7E8), Color(0xFFB84A7A), pro: true),
    CollageGradient('ocean', Color(0xFFBFE3F2), Color(0xFF1F5C73), pro: true),
    CollageGradient('gold', Color(0xFFF9EBC8), Color(0xFFC9973F), pro: true),
  ];

  static CollageGradient? byId(String? id) {
    for (final g in all) {
      if (g.id == id) return g;
    }
    return null;
  }
}

/// A decoded bitmap. Named so a file that paints collages never confuses the
/// engine's image with the Material `Image` widget.
typedef Bitmap = ui.Image;

/// One decoded photo, ready to paint. [bytes] are kept because the export
/// decodes the original file again at full size; the preview bitmap is capped
/// so a nine-photo collage does not hold hundreds of megabytes.
class Photo {
  const Photo({
    required this.bytes,
    required this.preview,
    required this.originalSize,
  });

  final Uint8List bytes;
  final Bitmap preview;
  final Size originalSize;

  void dispose() => preview.dispose();
}

/// Everything needed to draw a collage, with no widget state in it. The editor
/// preview and the exported file are painted from the same spec by the same
/// painter, which is what makes the saved file match the screen.
class CollageSpec {
  const CollageSpec({
    required this.template,
    required this.shape,
    required this.background,
    required this.crops,
    this.adjusts = const [],
    this.stickers = const [],
    required this.caption,
    required this.fontFamily,
    required this.captionScale,
    required this.captionColour,
    this.gradientId,
    this.gapScale = 1,
    this.radiusScale = 1,
    this.borderWidth = 0,
    this.borderColour = const Color(0xFFFFFFFF),
    this.captionShadow = false,
  });

  final CollageTemplate template;
  final CollageShape shape;
  final Color background;
  final List<Crop> crops;

  /// One per frame, parallel to [crops]; an empty list means every photo is
  /// shown as it came off the camera.
  final List<PhotoAdjust> adjusts;

  /// A sticker id per frame, or null for none. Stickers are drawn from code,
  /// so nothing here loads an asset.
  final List<String?> stickers;

  final String caption;
  final String fontFamily;
  final double captionScale;
  final Color captionColour;

  /// Gradient background id, or null for the flat [background] colour.
  final String? gradientId;

  /// Frame spacing and corner roundness multipliers (0 to 3).
  final double gapScale;
  final double radiusScale;

  /// Photo border width as a fraction of canvas width; 0 means no border.
  final double borderWidth;
  final Color borderColour;
  final bool captionShadow;

  bool get hasCaption => caption.trim().isNotEmpty;
}
