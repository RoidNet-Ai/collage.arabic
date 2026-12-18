import 'package:material_ui/material_ui.dart';

import '../app_config.dart';

/// One photo slot. Coordinates are fractions of the collage area, so a
/// template is resolution-free: the same numbers drive the editor preview
/// and the full-size export.
class Frame {
  const Frame(this.x, this.y, this.w, this.h);

  final double x, y, w, h;

  Rect toRect(Size size) => Rect.fromLTWH(
    x * size.width,
    y * size.height,
    w * size.width,
    h * size.height,
  );

  /// Reading order: top to bottom, and right to left in Arabic. Photos fill
  /// frames in this order, so the first photo a person adds lands where their
  /// eye starts rather than where a left-to-right designer's would.
  static int compare(Frame a, Frame b, {required bool rtl}) {
    const tolerance = 0.06;
    if ((a.y - b.y).abs() > tolerance) return a.y.compareTo(b.y);
    return rtl ? b.x.compareTo(a.x) : a.x.compareTo(b.x);
  }
}

/// How a template is dressed. Flat is a clean grid; paper puts every photo on
/// a white print with a soft shadow, which is the look the Arabic-stationery
/// templates borrow from printed photo albums.
enum CollageStyle { flat, paper }

class CollageTemplate {
  const CollageTemplate({
    required this.id,
    required this.frames,
    this.pro = false,
    this.style = CollageStyle.flat,
    this.forStory = false,
  });

  final String id;
  final List<Frame> frames;
  final bool pro;
  final CollageStyle style;

  /// Drawn for a tall 9:16 canvas rather than being a 4:5 layout stretched to
  /// fit one, so the frame sheet can say so instead of letting a story look
  /// like an afterthought.
  final bool forStory;

  int get photoCount => frames.length;

  /// Frame indices in the order photos are placed into them.
  List<int> placementOrder({required bool rtl}) {
    final indices = List<int>.generate(frames.length, (i) => i);
    indices.sort((a, b) => Frame.compare(frames[a], frames[b], rtl: rtl));
    return indices;
  }
}

/// The free frames and the Pro ones. Every layout is drawn
/// from plain rectangles, so no template depends on an image asset and every
/// one prints at any resolution.
abstract final class Templates {
  static final free = <CollageTemplate>[
    CollageTemplate(id: 'single_full', frames: [Frame(0, 0, 1, 1)]),
    CollageTemplate(
      id: 'trio_rows',
      frames: [
        Frame(0, 0, 1, 1 / 3),
        Frame(0, 1 / 3, 1, 1 / 3),
        Frame(0, 2 / 3, 1, 1 / 3),
      ],
    ),
    CollageTemplate(
      id: 'quad_paper',
      style: CollageStyle.paper,
      frames: [
        Frame(.02, .02, .46, .46),
        Frame(.52, .02, .46, .46),
        Frame(.02, .52, .46, .46),
        Frame(.52, .52, .46, .46),
      ],
    ),
    CollageTemplate(
      id: 'five_columns',
      frames: [for (var i = 0; i < 5; i++) Frame(i / 5, 0, 1 / 5, 1)],
    ),
    CollageTemplate(
      id: 'seven_band',
      frames: [
        Frame(0, 0, 1, .34),
        Frame(0, .34, 1 / 3, .33),
        Frame(1 / 3, .34, 1 / 3, .33),
        Frame(2 / 3, .34, 1 / 3, .33),
        Frame(0, .67, 1 / 3, .33),
        Frame(1 / 3, .67, 1 / 3, .33),
        Frame(2 / 3, .67, 1 / 3, .33),
      ],
    ),
    CollageTemplate(
      id: 'eight_band',
      frames: [
        for (var r = 0; r < 2; r++)
          for (var c = 0; c < 4; c++) Frame(c / 4, r / 2, .25, .5),
      ],
    ),
    CollageTemplate(
      id: 'duo_columns',
      frames: [Frame(0, 0, .5, 1), Frame(.5, 0, .5, 1)],
    ),
    CollageTemplate(
      id: 'duo_rows',
      frames: [Frame(0, 0, 1, .5), Frame(0, .5, 1, .5)],
    ),
    CollageTemplate(
      id: 'trio_hero',
      frames: [Frame(0, 0, .6, 1), Frame(.6, 0, .4, .5), Frame(.6, .5, .4, .5)],
    ),
    CollageTemplate(
      id: 'trio_columns',
      frames: [
        Frame(0, 0, 1 / 3, 1),
        Frame(1 / 3, 0, 1 / 3, 1),
        Frame(2 / 3, 0, 1 / 3, 1),
      ],
    ),
    CollageTemplate(
      id: 'quad_grid',
      frames: [
        Frame(0, 0, .5, .5),
        Frame(.5, 0, .5, .5),
        Frame(0, .5, .5, .5),
        Frame(.5, .5, .5, .5),
      ],
    ),
    CollageTemplate(
      id: 'quad_hero_top',
      frames: [
        Frame(0, 0, 1, .58),
        Frame(0, .58, 1 / 3, .42),
        Frame(1 / 3, .58, 1 / 3, .42),
        Frame(2 / 3, .58, 1 / 3, .42),
      ],
    ),
    CollageTemplate(
      id: 'five_mosaic',
      frames: [
        Frame(0, 0, .62, .62),
        Frame(.62, 0, .38, .31),
        Frame(.62, .31, .38, .31),
        Frame(0, .62, .5, .38),
        Frame(.5, .62, .5, .38),
      ],
    ),
    CollageTemplate(
      id: 'six_grid',
      frames: [
        for (var r = 0; r < 2; r++)
          for (var c = 0; c < 3; c++) Frame(c / 3, r / 2, 1 / 3, .5),
      ],
    ),
    CollageTemplate(
      id: 'nine_grid',
      frames: [
        for (var r = 0; r < 3; r++)
          for (var c = 0; c < 3; c++) Frame(c / 3, r / 3, 1 / 3, 1 / 3),
      ],
    ),
    CollageTemplate(
      id: 'strips_four',
      frames: [for (var i = 0; i < 4; i++) Frame(0, i / 4, 1, .25)],
    ),
    CollageTemplate(
      id: 'poster_three',
      frames: [
        Frame(0, 0, 1, .62),
        Frame(0, .62, .5, .38),
        Frame(.5, .62, .5, .38),
      ],
    ),
    CollageTemplate(
      id: 'paper_stack',
      style: CollageStyle.paper,
      frames: [
        Frame(.03, .02, .58, .55),
        Frame(.33, .2, .6, .56),
        Frame(.09, .42, .58, .52),
      ],
    ),
    CollageTemplate(
      id: 'story_duo_stack',
      forStory: true,
      frames: [Frame(0, 0, 1, .56), Frame(0, .56, 1, .44)],
    ),
    CollageTemplate(
      id: 'story_trio_stack',
      forStory: true,
      frames: [
        Frame(0, 0, 1, 1 / 3),
        Frame(0, 1 / 3, 1, 1 / 3),
        Frame(0, 2 / 3, 1, 1 / 3),
      ],
    ),
    CollageTemplate(
      id: 'story_hero_two',
      forStory: true,
      frames: [
        Frame(0, 0, 1, .62),
        Frame(0, .62, .5, .38),
        Frame(.5, .62, .5, .38),
      ],
    ),
    CollageTemplate(
      id: 'column_trio_hero',
      frames: [Frame(0, 0, .5, 1), Frame(.5, 0, .5, .5), Frame(.5, .5, .5, .5)],
    ),
    CollageTemplate(
      id: 'quad_stack_wide',
      frames: [
        Frame(0, 0, 1, .4),
        Frame(0, .4, .5, .3),
        Frame(.5, .4, .5, .3),
        Frame(0, .7, 1, .3),
      ],
    ),
    CollageTemplate(
      id: 'five_band',
      frames: [
        Frame(0, 0, 1, .36),
        Frame(0, .36, .5, .32),
        Frame(.5, .36, .5, .32),
        Frame(0, .68, .5, .32),
        Frame(.5, .68, .5, .32),
      ],
    ),
  ];

  static final pro = <CollageTemplate>[
    // 2 + 3 + 4 rows: the rhythm a full twelve-tile grid had, at the nine
    // photos the picker actually takes.
    CollageTemplate(
      id: 'nine_band_grid',
      pro: true,
      frames: [
        Frame(0, 0, .5, .34),
        Frame(.5, 0, .5, .34),
        for (var c = 0; c < 3; c++) Frame(c / 3, .34, 1 / 3, .33),
        for (var c = 0; c < 4; c++) Frame(c / 4, .67, .25, .33),
      ],
    ),
    CollageTemplate(
      id: 'seven_mosaic',
      pro: true,
      frames: [
        Frame(0, 0, .5, .5),
        Frame(.5, 0, .25, .5),
        Frame(.75, 0, .25, .5),
        Frame(0, .5, .25, .5),
        Frame(.25, .5, .25, .5),
        Frame(.5, .5, .5, .25),
        Frame(.5, .75, .5, .25),
      ],
    ),
    CollageTemplate(
      id: 'eight_grid',
      pro: true,
      frames: [
        for (var c = 0; c < 4; c++)
          for (var r = 0; r < 2; r++) Frame(c / 4, r / 2, .25, .5),
      ],
    ),
    CollageTemplate(
      id: 'duo_stagger',
      pro: true,
      style: CollageStyle.paper,
      frames: [Frame(0, 0, .72, .78), Frame(.28, .22, .72, .78)],
    ),
    CollageTemplate(
      id: 'trio_stagger',
      pro: true,
      style: CollageStyle.paper,
      frames: [
        Frame(0, 0, .6, .5),
        Frame(.2, .25, .6, .5),
        Frame(.4, .5, .6, .5),
      ],
    ),
    CollageTemplate(
      id: 'six_paper',
      pro: true,
      style: CollageStyle.paper,
      frames: [
        for (var r = 0; r < 2; r++)
          for (var c = 0; c < 3; c++) Frame(c / 3 + .01, r / 2 + .01, .31, .46),
      ],
    ),
    CollageTemplate(
      id: 'hero_four',
      pro: true,
      frames: [
        Frame(0, 0, .6, 1),
        Frame(.6, 0, .4, 1 / 3),
        Frame(.6, 1 / 3, .4, 1 / 3),
        Frame(.6, 2 / 3, .4, 1 / 3),
      ],
    ),
    CollageTemplate(
      id: 'four_columns',
      pro: true,
      frames: [for (var c = 0; c < 4; c++) Frame(c / 4, 0, .25, 1)],
    ),
    CollageTemplate(
      id: 'five_cross',
      pro: true,
      frames: [
        Frame(1 / 3, 1 / 3, 1 / 3, 1 / 3),
        Frame(0, 0, 1 / 3, 1 / 3),
        Frame(2 / 3, 0, 1 / 3, 1 / 3),
        Frame(0, 2 / 3, 1 / 3, 1 / 3),
        Frame(2 / 3, 2 / 3, 1 / 3, 1 / 3),
      ],
    ),
    CollageTemplate(
      id: 'eight_mosaic',
      pro: true,
      frames: [
        Frame(0, 0, .5, .5),
        Frame(.5, 0, .25, .25),
        Frame(.75, 0, .25, .25),
        Frame(.5, .25, .25, .25),
        Frame(.75, .25, .25, .25),
        Frame(0, .5, .25, .5),
        Frame(.25, .5, .25, .5),
        Frame(.5, .5, .5, .5),
      ],
    ),
    // One wide strip over two columns of four: the strip layout at nine.
    CollageTemplate(
      id: 'nine_strips',
      pro: true,
      frames: [
        Frame(0, 0, 1, .28),
        for (var c = 0; c < 2; c++)
          for (var r = 0; r < 4; r++) Frame(c / 2, .28 + r * .18, .5, .18),
      ],
    ),
    // A hero down the left, a 2x4 block beside it: the dense grid at nine.
    CollageTemplate(
      id: 'nine_hero_block',
      pro: true,
      frames: [
        Frame(0, 0, .5, 1),
        for (var r = 0; r < 4; r++)
          for (var c = 0; c < 2; c++) Frame(.5 + c * .25, r * .25, .25, .25),
      ],
    ),
    CollageTemplate(
      id: 'story_quad_stack',
      pro: true,
      forStory: true,
      frames: [for (var i = 0; i < 4; i++) Frame(0, i / 4, 1, .25)],
    ),
    CollageTemplate(
      id: 'story_hero_three',
      pro: true,
      forStory: true,
      frames: [
        Frame(0, 0, 1, .5),
        Frame(0, .5, 1 / 3, .5),
        Frame(1 / 3, .5, 1 / 3, .5),
        Frame(2 / 3, .5, 1 / 3, .5),
      ],
    ),
    CollageTemplate(
      id: 'story_six_rows',
      pro: true,
      forStory: true,
      frames: [for (var i = 0; i < 6; i++) Frame(0, i / 6, 1, 1 / 6)],
    ),
    CollageTemplate(
      id: 'nine_hero',
      pro: true,
      frames: [
        Frame(0, 0, 1, .4),
        for (var r = 0; r < 2; r++)
          for (var c = 0; c < 4; c++) Frame(c / 4, .4 + r * .3, .25, .3),
      ],
    ),
    CollageTemplate(
      id: 'eight_stack',
      pro: true,
      frames: [
        for (var r = 0; r < 4; r++)
          for (var c = 0; c < 2; c++) Frame(c / 2, r / 4, .5, .25),
      ],
    ),
    CollageTemplate(
      id: 'paper_trio_tilt',
      pro: true,
      style: CollageStyle.paper,
      frames: [
        Frame(.02, .02, .62, .6),
        Frame(.34, .22, .62, .58),
        Frame(.1, .5, .62, .48),
      ],
    ),
  ];

  static List<CollageTemplate> get all => [...free, ...pro];

  static CollageTemplate byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => byId('quad_grid'));

  /// The layout a photo count opens with: exact slots, no empty frame and
  /// no picked photo left out. This is the single rule every entry point
  /// (home pick, editor add, saved setup, deep link) goes through.
  static CollageTemplate forCount(int count) {
    const preferred = <int, String>{
      1: 'single_full',
      2: 'duo_columns',
      3: 'trio_hero',
      4: 'quad_grid',
      5: 'five_mosaic',
      6: 'six_grid',
      7: 'seven_band',
      8: 'eight_band',
      9: 'nine_grid',
    };
    final id = preferred[count.clamp(1, AppConfig.maxPhotos)];
    return byId(id ?? 'quad_grid');
  }

  /// Smallest free layout that holds [count] photos (exact when one exists).
  static CollageTemplate freeFitting(int count) {
    if (count <= AppConfig.maxPhotos) return forCount(count);
    return byId('nine_grid');
  }

  /// A locked Pro layout falls back to a free layout with the SAME number
  /// of slots, never to the first free layout: falling back to a 2-slot
  /// layout is what made 4 picked photos show as 2 (owner test 2026-12-18).
  static CollageTemplate freeFallbackFor(CollageTemplate template) =>
      template.pro ? freeFitting(template.photoCount) : template;
}

/// One-tap occasion preset: layout, gradient, caption and sticker together,
/// so a birthday or wedding collage starts finished-looking, not blank.
class OccasionPreset {
  const OccasionPreset({
    required this.id,
    required this.templateId,
    required this.gradientId,
    required this.captionAr,
    required this.captionEn,
    required this.sticker,
    this.shapeName = 'portrait',
  });
  final String id;
  final String templateId;
  final String gradientId;
  final String captionAr;
  final String captionEn;
  final String sticker;
  final String shapeName;

  static const all = <OccasionPreset>[
    OccasionPreset(
      id: 'birthday',
      templateId: 'quad_grid',
      gradientId: 'sunset',
      captionAr: 'عيد ميلاد سعيد',
      captionEn: 'Happy birthday',
      sticker: 'star',
    ),
    OccasionPreset(
      id: 'wedding',
      templateId: 'trio_hero',
      gradientId: 'rose',
      captionAr: 'ألف مبروك',
      captionEn: 'Congratulations',
      sticker: 'heart',
    ),
    OccasionPreset(
      id: 'baby',
      templateId: 'quad_paper',
      gradientId: 'sky',
      captionAr: 'أهلًا بالمولود',
      captionEn: 'Welcome, baby',
      sticker: 'sun',
    ),
    OccasionPreset(
      id: 'graduation',
      templateId: 'five_mosaic',
      gradientId: 'night',
      captionAr: 'مبروك التخرج',
      captionEn: 'Happy graduation',
      sticker: 'rosette',
    ),
    OccasionPreset(
      id: 'travel',
      templateId: 'six_grid',
      gradientId: 'sea',
      captionAr: 'ذكريات سفر',
      captionEn: 'Travel memories',
      sticker: 'palm',
    ),
    OccasionPreset(
      id: 'ramadan',
      templateId: 'trio_hero',
      gradientId: 'night',
      captionAr: 'رمضان كريم',
      captionEn: 'Ramadan Kareem',
      sticker: 'lantern',
    ),
    OccasionPreset(
      id: 'family',
      templateId: 'nine_grid',
      gradientId: 'peach',
      captionAr: 'لحظات عائلية',
      captionEn: 'Family moments',
      sticker: 'heart',
    ),
    OccasionPreset(
      id: 'story',
      templateId: 'story_trio_stack',
      gradientId: 'violet',
      captionAr: 'قصتي اليوم',
      captionEn: 'My story today',
      sticker: 'wave',
      shapeName: 'story',
    ),
  ];

  static OccasionPreset? byId(String id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }
}
