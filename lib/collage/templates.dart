import 'package:material_ui/material_ui.dart';

/// One photo slot. Coordinates are fractions of the collage area, so a
/// template is resolution-free: the same numbers drive the editor preview
/// and the full-size export.
class Frame {
  const Frame(this.x, this.y, this.w, this.h);

  final double x, y, w, h;

  Rect toRect(Size size) =>
      Rect.fromLTWH(x * size.width, y * size.height, w * size.width, h * size.height);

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
  });

  final String id;
  final List<Frame> frames;
  final bool pro;
  final CollageStyle style;

  int get photoCount => frames.length;

  /// Frame indices in the order photos are placed into them.
  List<int> placementOrder({required bool rtl}) {
    final indices = List<int>.generate(frames.length, (i) => i);
    indices.sort((a, b) => Frame.compare(frames[a], frames[b], rtl: rtl));
    return indices;
  }
}

/// The twelve free frames and the twelve Pro ones. Every layout is drawn from
/// plain rectangles, so no template depends on an image asset and every one
/// prints at any resolution.
abstract final class Templates {
  static final free = <CollageTemplate>[
    CollageTemplate(id: 'duo_columns', frames: [Frame(0, 0, .5, 1), Frame(.5, 0, .5, 1)]),
    CollageTemplate(id: 'duo_rows', frames: [Frame(0, 0, 1, .5), Frame(0, .5, 1, .5)]),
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
      frames: [Frame(0, 0, 1, .62), Frame(0, .62, .5, .38), Frame(.5, .62, .5, .38)],
    ),
    CollageTemplate(
      id: 'paper_stack',
      style: CollageStyle.paper,
      frames: [Frame(.03, .02, .58, .55), Frame(.33, .2, .6, .56), Frame(.09, .42, .58, .52)],
    ),
  ];

  static final pro = <CollageTemplate>[
    CollageTemplate(
      id: 'twelve_grid',
      pro: true,
      frames: [
        for (var r = 0; r < 4; r++)
          for (var c = 0; c < 3; c++) Frame(c / 3, r / 4, 1 / 3, .25),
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
      frames: [Frame(0, 0, .6, .5), Frame(.2, .25, .6, .5), Frame(.4, .5, .6, .5)],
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
    CollageTemplate(
      id: 'ten_strips',
      pro: true,
      frames: [
        for (var c = 0; c < 2; c++)
          for (var r = 0; r < 5; r++) Frame(c / 2, r / 5, .5, .2),
      ],
    ),
    CollageTemplate(
      id: 'sixteen_grid',
      pro: true,
      frames: [
        for (var r = 0; r < 4; r++)
          for (var c = 0; c < 4; c++) Frame(c / 4, r / 4, .25, .25),
      ],
    ),
  ];

  static List<CollageTemplate> get all => [...free, ...pro];

  static CollageTemplate byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => free[4]);
}
