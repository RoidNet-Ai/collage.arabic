import 'package:material_ui/material_ui.dart';

import '../app_config.dart';
import 'crop.dart';
import 'model.dart';
import 'stickers.dart';
import 'templates.dart';

/// The live state of one collage being made. It is a plain [ChangeNotifier]
/// because it belongs to a single editor screen; the app-wide facts (language,
/// theme, purchases, recents) are the ones that live in providers.
class CollageDraft extends ChangeNotifier {
  CollageDraft({
    required CollageTemplate template,
    required this.rtl,
    CollageShape shape = CollageShape.portrait,
  }) {
    _template = template;
    _shape = shape;
    _resize();
  }

  final bool rtl;

  late CollageTemplate _template;
  CollageShape _shape = CollageShape.portrait;
  Color _background = freeBackgrounds.first;
  String? _gradientId;
  double _gapScale = 1;
  double _radiusScale = 1;
  double _borderWidth = 0;
  Color _borderColour = const Color(0xFFFFFFFF);
  bool _captionShadow = false;
  String _caption = '';
  CaptionFont _font = CaptionFont.all.first;
  double _captionScale = 1;
  Color _captionColour = captionColours.first;
  final List<Photo?> _photos = [];
  final List<Crop> _crops = [];
  final List<PhotoAdjust> _adjusts = [];
  final List<String?> _stickers = [];
  int? _selected;
  bool _swapMode = false;
  bool _saved = false;
  bool _touched = false;

  CollageTemplate get template => _template;
  CollageShape get shape => _shape;
  Color get background => _background;
  String? get gradientId => _gradientId;
  double get gapScale => _gapScale;
  double get radiusScale => _radiusScale;
  double get borderWidth => _borderWidth;
  Color get borderColour => _borderColour;
  bool get captionShadow => _captionShadow;
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  String get caption => _caption;
  CaptionFont get font => _font;
  double get captionScale => _captionScale;
  Color get captionColour => _captionColour;
  List<Photo?> get photos => List.unmodifiable(_photos);
  List<Crop> get crops => List.unmodifiable(_crops);
  List<PhotoAdjust> get adjusts => List.unmodifiable(_adjusts);
  List<String?> get stickers => List.unmodifiable(_stickers);
  int? get selected => _selected;
  bool get swapMode => _swapMode;
  bool get saved => _saved;

  bool get isDirty => _touched || _photos.any((p) => p != null);
  int get filled => _photos.whereType<Photo>().length;
  bool get isEmpty => filled == 0;
  int get emptyFrames => _photos.where((p) => p == null).length;

  List<Bitmap?> get images => [for (final photo in _photos) photo?.preview];

  CollageSpec get spec => CollageSpec(
    template: _template,
    shape: _shape,
    background: _background,
    crops: _crops,
    adjusts: _adjusts,
    stickers: _stickers,
    caption: _caption,
    fontFamily: _font.family,
    captionScale: _captionScale,
    captionColour: _captionColour,
    gradientId: _gradientId,
    gapScale: _gapScale,
    radiusScale: _radiusScale,
    borderWidth: _borderWidth,
    borderColour: _borderColour,
    captionShadow: _captionShadow,
  );

  void _resize() {
    while (_photos.length < _template.photoCount) {
      _photos.add(null);
      _crops.add(const Crop());
      _adjusts.add(const PhotoAdjust());
      _stickers.add(null);
    }
    while (_photos.length > _template.photoCount) {
      // No dispose here: an undo snapshot may still hold this photo.
      _photos.removeLast();
      _crops.removeLast();
      _adjusts.removeLast();
      _stickers.removeLast();
    }
    if (_selected != null && _selected! >= _template.photoCount) {
      _selected = null;
    }
  }

  void _changed() {
    _touched = true;
    notifyListeners();
  }

  // Undo/redo: a snapshot is the whole draft state. Photo objects are shared
  // by reference, so nothing is disposed while a snapshot may restore it;
  // previews are freed once, for the unique photos, in dispose().
  final List<_Snapshot> _undo = [];
  final List<_Snapshot> _redo = [];
  DateTime _lastSnapshotAt = DateTime.fromMillisecondsSinceEpoch(0);

  _Snapshot _snapshot() => _Snapshot(
    template: _template,
    shape: _shape,
    background: _background,
    gradientId: _gradientId,
    gapScale: _gapScale,
    radiusScale: _radiusScale,
    borderWidth: _borderWidth,
    borderColour: _borderColour,
    captionShadow: _captionShadow,
    caption: _caption,
    font: _font,
    captionScale: _captionScale,
    captionColour: _captionColour,
    photos: List.of(_photos),
    crops: List.of(_crops),
    adjusts: List.of(_adjusts),
    stickers: List.of(_stickers),
    selected: _selected,
  );

  void _restore(_Snapshot s) {
    _template = s.template;
    _shape = s.shape;
    _background = s.background;
    _gradientId = s.gradientId;
    _gapScale = s.gapScale;
    _radiusScale = s.radiusScale;
    _borderWidth = s.borderWidth;
    _borderColour = s.borderColour;
    _captionShadow = s.captionShadow;
    _caption = s.caption;
    _font = s.font;
    _captionScale = s.captionScale;
    _captionColour = s.captionColour;
    _photos
      ..clear()
      ..addAll(s.photos);
    _crops
      ..clear()
      ..addAll(s.crops);
    _adjusts
      ..clear()
      ..addAll(s.adjusts);
    _stickers
      ..clear()
      ..addAll(s.stickers);
    _selected = s.selected;
    _swapMode = false;
  }

  /// Records the state before a change. Rapid repeats (slider drags, typing)
  /// coalesce into one undo step.
  void pushUndo({bool coalesce = false}) {
    final now = DateTime.now();
    if (coalesce && now.difference(_lastSnapshotAt).inMilliseconds < 900) {
      return;
    }
    _lastSnapshotAt = now;
    _undo.add(_snapshot());
    if (_undo.length > 40) _undo.removeAt(0);
    _redo.clear();
  }

  void undo() {
    if (_undo.isEmpty) return;
    _redo.add(_snapshot());
    _restore(_undo.removeLast());
    _changed();
  }

  void redo() {
    if (_redo.isEmpty) return;
    _undo.add(_snapshot());
    _restore(_redo.removeLast());
    _changed();
  }

  /// Changes layout. Returns false and changes nothing when the new layout
  /// holds fewer photos than are already placed: a layout change must never
  /// silently throw a picked photo away (owner test 2026-12-18).
  bool setTemplate(CollageTemplate template) {
    if (template.id == _template.id) return true;
    if (template.photoCount < filled) return false;
    pushUndo();
    // Keep photos in reading order across the change.
    final oldOrder = _template.placementOrder(rtl: rtl);
    final keptPhotos = <Photo?>[
      for (final i in oldOrder)
        if (i < _photos.length && _photos[i] != null) _photos[i],
    ];
    final keptCrops = <Crop>[
      for (final i in oldOrder)
        if (i < _photos.length && _photos[i] != null) _crops[i],
    ];
    final keptAdjusts = <PhotoAdjust>[
      for (final i in oldOrder)
        if (i < _photos.length && _photos[i] != null) _adjusts[i],
    ];
    final keptStickers = <String?>[
      for (final i in oldOrder)
        if (i < _photos.length && _photos[i] != null) _stickers[i],
    ];
    _template = template;
    _photos.clear();
    _crops.clear();
    _adjusts.clear();
    _stickers.clear();
    _resize();
    final newOrder = _template.placementOrder(rtl: rtl);
    for (var k = 0; k < keptPhotos.length && k < newOrder.length; k++) {
      final i = newOrder[k];
      _photos[i] = keptPhotos[k];
      _crops[i] = keptCrops[k];
      _adjusts[i] = keptAdjusts[k];
      _stickers[i] = keptStickers[k];
    }
    _selected = null;
    _swapMode = false;
    _changed();
    return true;
  }

  /// Adds picked photos, growing the layout first so every picked photo is
  /// shown: 4 photos picked into a 2-slot layout become a 4-slot layout.
  /// Returns how many were placed (capped at 9 total).
  int addPhotos(List<Photo> incoming) {
    if (incoming.isEmpty) return 0;
    final wanted = (filled + incoming.length).clamp(1, AppConfig.maxPhotos);
    pushUndo();
    if (wanted > _template.photoCount) {
      final bigger = Templates.freeFitting(wanted);
      // Direct assignment, not setTemplate: this is one undo step.
      final oldOrder = _template.placementOrder(rtl: rtl);
      final kept = <(Photo, Crop, PhotoAdjust, String?)>[
        for (final i in oldOrder)
          if (i < _photos.length && _photos[i] != null)
            (_photos[i]!, _crops[i], _adjusts[i], _stickers[i]),
      ];
      _template = bigger;
      _photos.clear();
      _crops.clear();
      _adjusts.clear();
      _stickers.clear();
      _resize();
      final newOrder = _template.placementOrder(rtl: rtl);
      for (var k = 0; k < kept.length && k < newOrder.length; k++) {
        final i = newOrder[k];
        _photos[i] = kept[k].$1;
        _crops[i] = kept[k].$2;
        _adjusts[i] = kept[k].$3;
        _stickers[i] = kept[k].$4;
      }
    }
    final placed = fillPhotos(incoming, record: false);
    _changed();
    return placed;
  }

  /// Shuffles the placed photos into a new order.
  void shufflePhotos() {
    final order = _template.placementOrder(rtl: rtl);
    final items = <(Photo, Crop, PhotoAdjust, String?)>[
      for (final i in order)
        if (_photos[i] != null)
          (_photos[i]!, _crops[i], _adjusts[i], _stickers[i]),
    ];
    if (items.length < 2) return;
    pushUndo();
    items.shuffle();
    for (var k = 0; k < order.length; k++) {
      final i = order[k];
      if (k < items.length) {
        _photos[i] = items[k].$1;
        _crops[i] = items[k].$2;
        _adjusts[i] = items[k].$3;
        _stickers[i] = items[k].$4;
      } else {
        _photos[i] = null;
      }
    }
    _changed();
  }

  void applyPreset(OccasionPreset preset, {required bool arabic}) {
    pushUndo();
    final template = Templates.byId(preset.templateId);
    if (template.photoCount >= filled) {
      // Inline layout swap inside this one undo step.
      final oldOrder = _template.placementOrder(rtl: rtl);
      final kept = <Photo?>[
        for (final i in oldOrder)
          if (i < _photos.length && _photos[i] != null) _photos[i],
      ];
      _template = template;
      _photos.clear();
      _crops.clear();
      _adjusts.clear();
      _stickers.clear();
      _resize();
      final newOrder = _template.placementOrder(rtl: rtl);
      for (var k = 0; k < kept.length && k < newOrder.length; k++) {
        _photos[newOrder[k]] = kept[k];
      }
    }
    _shape = CollageShape.values.firstWhere(
      (s) => s.name == preset.shapeName,
      orElse: () => CollageShape.portrait,
    );
    _gradientId = preset.gradientId;
    _caption = arabic ? preset.captionAr : preset.captionEn;
    _captionColour = const Color(0xFFFFFFFF);
    _captionShadow = true;
    for (var i = 0; i < _stickers.length; i++) {
      _stickers[i] = _photos[i] != null ? preset.sticker : null;
    }
    _changed();
  }

  void setShape(CollageShape shape) {
    if (shape == _shape) return;
    pushUndo();
    _shape = shape;
    _changed();
  }

  void setBackground(Color colour) {
    pushUndo(coalesce: true);
    _background = colour;
    _gradientId = null;
    _changed();
  }

  void setGradient(String? id) {
    pushUndo(coalesce: true);
    _gradientId = id;
    _changed();
  }

  void setGapScale(double value) {
    pushUndo(coalesce: true);
    _gapScale = value.clamp(0, 3);
    _changed();
  }

  void setRadiusScale(double value) {
    pushUndo(coalesce: true);
    _radiusScale = value.clamp(0, 3);
    _changed();
  }

  void setBorderWidth(double value) {
    pushUndo(coalesce: true);
    _borderWidth = value.clamp(0, 0.03);
    _changed();
  }

  void setBorderColour(Color colour) {
    pushUndo(coalesce: true);
    _borderColour = colour;
    if (_borderWidth == 0) _borderWidth = 0.008;
    _changed();
  }

  void setCaptionShadow(bool value) {
    pushUndo();
    _captionShadow = value;
    _changed();
  }

  void setCaption(String value) {
    pushUndo(coalesce: true);
    _caption = value;
    _changed();
  }

  void setFont(CaptionFont font) {
    pushUndo();
    _font = font;
    _changed();
  }

  void setCaptionScale(double value) {
    pushUndo(coalesce: true);
    _captionScale = value.clamp(0.6, 2.0);
    _changed();
  }

  void setCaptionColour(Color colour) {
    pushUndo(coalesce: true);
    _captionColour = colour;
    _changed();
  }

  /// Opening from a saved setup is not the person editing: the editor starts
  /// clean so leaving it straight away asks nothing.
  void clearTouched() {
    _touched = false;
    _undo.clear();
    _redo.clear();
    notifyListeners();
  }

  void select(int? index) {
    _selected = index;
    notifyListeners();
  }

  void toggleSwap() {
    _swapMode = !_swapMode;
    notifyListeners();
  }

  void setPhoto(int index, Photo photo) {
    if (index < 0 || index >= _photos.length) return;
    pushUndo();
    _photos[index] = photo;
    _crops[index] = const Crop();
    _adjusts[index] = const PhotoAdjust();
    _selected = index;
    _changed();
  }

  /// Fills empty frames in reading order, which is right-to-left in Arabic.
  /// Returns how many photos were placed.
  int fillPhotos(List<Photo> incoming, {bool record = true}) {
    if (record && incoming.isNotEmpty) pushUndo();
    final order = _template.placementOrder(rtl: rtl);
    var placed = 0;
    for (final index in order) {
      if (placed >= incoming.length) break;
      if (_photos[index] != null) continue;
      _photos[index] = incoming[placed++];
      _crops[index] = const Crop();
    }
    if (placed > 0) _changed();
    return placed;
  }

  void clearPhoto(int index) {
    if (index < 0 || index >= _photos.length) return;
    pushUndo();
    _photos[index] = null;
    _crops[index] = const Crop();
    _adjusts[index] = const PhotoAdjust();
    _stickers[index] = null;
    _changed();
  }

  void swapFrames(int a, int b) {
    if (a == b || a < 0 || b < 0 || a >= _photos.length || b >= _photos.length) {
      return;
    }
    pushUndo();
    final photo = _photos[a];
    _photos[a] = _photos[b];
    _photos[b] = photo;
    final crop = _crops[a];
    _crops[a] = _crops[b];
    _crops[b] = crop;
    final adjust = _adjusts[a];
    _adjusts[a] = _adjusts[b];
    _adjusts[b] = adjust;
    final sticker = _stickers[a];
    _stickers[a] = _stickers[b];
    _stickers[b] = sticker;
    _swapMode = false;
    _selected = b;
    _changed();
  }

  /// Adjustments are free for everyone: light, contrast, warmth, a quarter
  /// turn and a mirror, none of them gated.
  void setAdjust(int index, PhotoAdjust adjust) {
    if (index < 0 || index >= _adjusts.length) return;
    pushUndo(coalesce: true);
    _adjusts[index] = adjust;
    _changed();
  }

  PhotoAdjust adjustAt(int index) =>
      index >= 0 && index < _adjusts.length ? _adjusts[index] : const PhotoAdjust();

  void rotatePhoto(int index) =>
      setAdjust(index, adjustAt(index).rotated());

  void flipPhoto(int index) => setAdjust(index, adjustAt(index).flipped());

  void resetAdjust(int index) => setAdjust(index, const PhotoAdjust());

  void setSticker(int index, String? sticker) {
    if (index < 0 || index >= _stickers.length) return;
    pushUndo();
    _stickers[index] = sticker != null && Stickers.has(sticker) ? sticker : null;
    _changed();
  }

  String? stickerAt(int index) =>
      index >= 0 && index < _stickers.length ? _stickers[index] : null;

  void panBy(int index, Offset delta) {
    if (index < 0 || index >= _crops.length) return;
    _crops[index] = _crops[index].panned(delta);
    notifyListeners();
  }

  void zoomTo(int index, double zoom) {
    if (index < 0 || index >= _crops.length) return;
    _crops[index] = _crops[index].zoomedTo(zoom);
    notifyListeners();
  }

  void resetCrop(int index) {
    if (index < 0 || index >= _crops.length) return;
    _crops[index] = const Crop();
    _changed();
  }

  void markSaved() {
    _saved = true;
    notifyListeners();
  }

  @override
  void dispose() {
    final unique = <Photo>{
      for (final photo in _photos) ?photo,
      for (final s in [..._undo, ..._redo])
        for (final photo in s.photos) ?photo,
    };
    for (final photo in unique) {
      photo.dispose();
    }
    super.dispose();
  }
}

class _Snapshot {
  const _Snapshot({
    required this.template,
    required this.shape,
    required this.background,
    required this.gradientId,
    required this.gapScale,
    required this.radiusScale,
    required this.borderWidth,
    required this.borderColour,
    required this.captionShadow,
    required this.caption,
    required this.font,
    required this.captionScale,
    required this.captionColour,
    required this.photos,
    required this.crops,
    required this.adjusts,
    required this.stickers,
    required this.selected,
  });
  final CollageTemplate template;
  final CollageShape shape;
  final Color background;
  final String? gradientId;
  final double gapScale;
  final double radiusScale;
  final double borderWidth;
  final Color borderColour;
  final bool captionShadow;
  final String caption;
  final CaptionFont font;
  final double captionScale;
  final Color captionColour;
  final List<Photo?> photos;
  final List<Crop> crops;
  final List<PhotoAdjust> adjusts;
  final List<String?> stickers;
  final int? selected;
}
