import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_config.dart';
import 'export.dart';
import 'model.dart';
import 'templates.dart';

/// A collage this app saved, kept on the device so it can be sent again
/// without rebuilding it.
class RecentCollage {
  const RecentCollage({
    required this.path,
    required this.templateId,
    required this.format,
    required this.createdAt,
    required this.width,
    required this.height,
  });

  final String path;
  final String templateId;
  final String format;
  final DateTime createdAt;
  final int width;
  final int height;

  CollageTemplate get template => Templates.byId(templateId);

  File get file => File(path);

  Map<String, Object?> toJson() => {
    'path': path,
    'template': templateId,
    'format': format,
    'created': createdAt.toIso8601String(),
    'w': width,
    'h': height,
  };

  static RecentCollage? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final path = raw['path'];
    final created = raw['created'];
    if (path is! String || created is! String) return null;
    final at = DateTime.tryParse(created);
    if (at == null) return null;
    return RecentCollage(
      path: path,
      templateId: raw['template'] as String? ?? '',
      format: raw['format'] as String? ?? 'jpg',
      createdAt: at,
      width: (raw['w'] as num?)?.toInt() ?? 0,
      height: (raw['h'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Writes the exported bytes to a file the rest of the app can hand to the
/// share sheet or the save dialog, and keeps a private copy for the Recent
/// list.
abstract final class CollageFiles {
  static Future<Directory> _cacheDir() async {
    final base = await getTemporaryDirectory();
    final dir = Directory(p.join(base.path, 'exports'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<Directory> _libraryDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'collages'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static String fileName(DateTime at, CollageFormat format) {
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp =
        '${at.year}${two(at.month)}${two(at.day)}-${two(at.hour)}${two(at.minute)}${two(at.second)}';
    return 'collage-$stamp.${format.extension}';
  }

  static Future<File> writeTemp(Uint8List bytes, String name) async {
    final dir = await _cacheDir();
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// The system save dialog (Storage Access Framework on Android), so the file
  /// lands wherever the person chooses instead of a folder the app picked.
  static Future<bool> saveToDevice({
    required Uint8List bytes,
    required String name,
    required CollageFormat format,
  }) async {
    final file = await writeTemp(bytes, name);
    final saved = await FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(
        sourceFilePath: file.path,
        fileName: name,
        mimeTypesFilter: [format.mime],
        localOnly: true,
      ),
    );
    return saved != null;
  }

  static Future<bool> share({
    required Uint8List bytes,
    required String name,
    required CollageFormat format,
    Rect? anchor,
  }) async {
    final file = await writeTemp(bytes, name);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: format.mime)],
        sharePositionOrigin: anchor,
      ),
    );
    return result.status == ShareResultStatus.success;
  }

  static Future<RecentCollage?> keep({
    required Uint8List bytes,
    required String name,
    required CollageTemplate template,
    required ExportResult result,
  }) async {
    final dir = await _libraryDir();
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    final entry = RecentCollage(
      path: file.path,
      templateId: template.id,
      format: result.format.extension,
      createdAt: DateTime.now(),
      width: result.width,
      height: result.height,
    );
    final list = [entry, ...await load()];
    final trimmed = list.take(AppConfig.maxRecents).toList();
    for (final dropped in list.skip(AppConfig.maxRecents)) {
      await _deleteQuietly(dropped);
    }
    await _writeIndex(trimmed);
    return entry;
  }

  /// The setup of the last collage saved on this device: the frame, the shape
  /// and the caption style, with no photos in it. Enough to start the next
  /// collage in one tap without asking a single question.
  static Future<void> keepSetup(CollageSpec spec) async {
    final setup = <String, Object?>{
      'template': spec.template.id,
      'shape': spec.shape.name,
      'background': spec.background.toARGB32(),
      'font': spec.fontFamily,
      'caption': spec.caption,
      'scale': spec.captionScale,
      'colour': spec.captionColour.toARGB32(),
      'gradient': spec.gradientId,
      'gap': spec.gapScale,
      'radius': spec.radiusScale,
      'border': spec.borderWidth,
      'shadow': spec.captionShadow,
    };
    await SharedPreferencesAsync().setString(
      AppConfig.lastSetupKey,
      jsonEncode(setup),
    );
  }

  static Future<LastSetup?> loadSetup() async {
    try {
      final raw = await SharedPreferencesAsync().getString(
        AppConfig.lastSetupKey,
      );
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return LastSetup.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  static Future<List<RecentCollage>> load() async {
    try {
      final raw = await SharedPreferencesAsync().getString(
        AppConfig.recentsKey,
      );
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [for (final item in decoded) ?RecentCollage.fromJson(item)];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> remove(RecentCollage entry) async {
    final list = await load();
    await _writeIndex(list.where((e) => e.path != entry.path).toList());
    await _deleteQuietly(entry);
  }

  static Future<void> _writeIndex(List<RecentCollage> list) async {
    await SharedPreferencesAsync().setString(
      AppConfig.recentsKey,
      jsonEncode([for (final entry in list) entry.toJson()]),
    );
  }

  static Future<void> _deleteQuietly(RecentCollage entry) async {
    try {
      final file = entry.file;
      if (await file.exists()) await file.delete();
    } catch (_) {
      // A file that is already gone is the state we wanted anyway.
    }
  }
}

/// What one tap brings back: the same frame, shape and caption style, with the
/// photos left for the person to pick.
class LastSetup {
  const LastSetup({
    required this.template,
    required this.shape,
    required this.background,
    required this.fontFamily,
    required this.caption,
    required this.captionScale,
    required this.captionColour,
    this.gradientId,
    this.gapScale = 1,
    this.radiusScale = 1,
    this.borderWidth = 0,
    this.captionShadow = false,
  });

  final CollageTemplate template;
  final CollageShape shape;
  final Color background;
  final String fontFamily;
  final String caption;
  final double captionScale;
  final Color captionColour;
  final String? gradientId;
  final double gapScale;
  final double radiusScale;
  final double borderWidth;
  final bool captionShadow;

  static LastSetup? fromJson(Map<dynamic, dynamic> raw) {
    final id = raw['template'];
    if (id is! String) return null;
    final template = Templates.all.where((t) => t.id == id).firstOrNull;
    if (template == null) return null;
    final shapeName = raw['shape'];
    final shape = CollageShape.values
        .where((s) => s.name == shapeName)
        .firstOrNull;
    final background = raw['background'];
    final colour = raw['colour'];
    return LastSetup(
      template: template,
      shape: shape ?? CollageShape.portrait,
      background: background is int
          ? Color(background)
          : freeBackgrounds.first,
      fontFamily: raw['font'] as String? ?? CaptionFont.all.first.family,
      caption: raw['caption'] as String? ?? '',
      captionScale: (raw['scale'] as num?)?.toDouble() ?? 1,
      captionColour: colour is int ? Color(colour) : captionColours.first,
      gradientId: raw['gradient'] as String?,
      gapScale: (raw['gap'] as num?)?.toDouble() ?? 1,
      radiusScale: (raw['radius'] as num?)?.toDouble() ?? 1,
      borderWidth: (raw['border'] as num?)?.toDouble() ?? 0,
      captionShadow: raw['shadow'] == true,
    );
  }
}
