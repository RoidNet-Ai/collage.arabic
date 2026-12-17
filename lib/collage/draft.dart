import 'package:material_ui/material_ui.dart';

import 'crop.dart';
import 'model.dart';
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
  String _caption = '';
  CaptionFont _font = CaptionFont.all.first;
  double _captionScale = 1;
  Color _captionColour = captionColours.first;
  final List<Photo?> _photos = [];
  final List<Crop> _crops = [];
  int? _selected;
  bool _swapMode = false;
  bool _saved = false;
  bool _touched = false;

  CollageTemplate get template => _template;
  CollageShape get shape => _shape;
  Color get background => _background;
  String get caption => _caption;
  CaptionFont get font => _font;
  double get captionScale => _captionScale;
  Color get captionColour => _captionColour;
  List<Photo?> get photos => List.unmodifiable(_photos);
  List<Crop> get crops => List.unmodifiable(_crops);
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
    caption: _caption,
    fontFamily: _font.family,
    captionScale: _captionScale,
    captionColour: _captionColour,
  );

  void _resize() {
    while (_photos.length < _template.photoCount) {
      _photos.add(null);
      _crops.add(const Crop());
    }
    while (_photos.length > _template.photoCount) {
      _photos.removeLast()?.dispose();
      _crops.removeLast();
    }
    if (_selected != null && _selected! >= _template.photoCount) {
      _selected = null;
    }
  }

  void _changed() {
    _touched = true;
    notifyListeners();
  }

  void setTemplate(CollageTemplate template) {
    if (template.id == _template.id) return;
    _template = template;
    _resize();
    _swapMode = false;
    _changed();
  }

  void setShape(CollageShape shape) {
    if (shape == _shape) return;
    _shape = shape;
    _changed();
  }

  void setBackground(Color colour) {
    _background = colour;
    _changed();
  }

  void setCaption(String value) {
    _caption = value;
    _changed();
  }

  void setFont(CaptionFont font) {
    _font = font;
    _changed();
  }

  void setCaptionScale(double value) {
    _captionScale = value.clamp(0.6, 2.0);
    _changed();
  }

  void setCaptionColour(Color colour) {
    _captionColour = colour;
    _changed();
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
    _photos[index]?.dispose();
    _photos[index] = photo;
    _crops[index] = const Crop();
    _selected = index;
    _changed();
  }

  /// Fills empty frames in reading order, which is right-to-left in Arabic.
  /// Returns how many photos were placed.
  int fillPhotos(List<Photo> incoming) {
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
    _photos[index]?.dispose();
    _photos[index] = null;
    _crops[index] = const Crop();
    _changed();
  }

  void swapFrames(int a, int b) {
    if (a == b || a < 0 || b < 0 || a >= _photos.length || b >= _photos.length) {
      return;
    }
    final photo = _photos[a];
    _photos[a] = _photos[b];
    _photos[b] = photo;
    final crop = _crops[a];
    _crops[a] = _crops[b];
    _crops[b] = crop;
    _swapMode = false;
    _selected = b;
    _changed();
  }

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
    for (final photo in _photos) {
      photo?.dispose();
    }
    super.dispose();
  }
}
