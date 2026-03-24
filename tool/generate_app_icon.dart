// Regenerates assets/image/app_icon.png and app_icon_foreground.png from
// assets/image/logo_source.png (tight crop + ~75% width like Grab-style icons).
//
// Run from repo root: dart run tool/generate_app_icon.dart

import 'dart:io';

import 'package:image/image.dart' as img;

const _sourcePath = 'assets/image/logo_source.png';
const _outFullPath = 'assets/image/app_icon.png';
const _outForegroundPath = 'assets/image/app_icon_foreground.png';
const _canvasSize = 1024;
/// Logo width as fraction of icon (Grab-style fill; adaptive safe zone is ~66%).
const _widthFill = 0.76;

bool _isInk(img.Pixel p) {
  final a = p.a.toInt();
  if (a < 12) return false;
  final r = p.r.toInt();
  final g = p.g.toInt();
  final b = p.b.toInt();
  return !(r > 248 && g > 248 && b > 248);
}

({int x, int y, int w, int h})? _inkBounds(img.Image image) {
  var minX = image.width;
  var minY = image.height;
  var maxX = 0;
  var maxY = 0;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      if (_isInk(image.getPixel(x, y))) {
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
  }
  if (minX > maxX) return null;
  const pad = 4;
  minX = (minX - pad).clamp(0, image.width - 1);
  minY = (minY - pad).clamp(0, image.height - 1);
  maxX = (maxX + pad).clamp(0, image.width - 1);
  maxY = (maxY + pad).clamp(0, image.height - 1);
  return (x: minX, y: minY, w: maxX - minX + 1, h: maxY - minY + 1);
}

void main() {
  final root = Directory.current.path;
  final sourceFile = File('$root/$_sourcePath');
  if (!sourceFile.existsSync()) {
    stderr.writeln('Missing $_sourcePath — add your logo PNG there first.');
    exitCode = 1;
    return;
  }

  final bytes = sourceFile.readAsBytesSync();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    stderr.writeln('Could not decode $_sourcePath');
    exitCode = 1;
    return;
  }

  final bounds = _inkBounds(decoded);
  if (bounds == null) {
    stderr.writeln('No non-background pixels found in source.');
    exitCode = 1;
    return;
  }

  var cropped = img.copyCrop(
    decoded,
    x: bounds.x,
    y: bounds.y,
    width: bounds.w,
    height: bounds.h,
  );

  final targetW = (_canvasSize * _widthFill).round();
  final scaled = img.copyResize(
    cropped,
    width: targetW,
    interpolation: img.Interpolation.cubic,
  );

  final white = img.ColorRgba8(255, 255, 255, 255);
  final transparent = img.ColorRgba8(0, 0, 0, 0);

  final full = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  )..clear(white);
  img.compositeImage(full, scaled, center: true);

  final fg = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  )..clear(transparent);
  img.compositeImage(fg, scaled, center: true);

  File('$root/$_outFullPath')
      .writeAsBytesSync(img.encodePng(full), flush: true);
  File('$root/$_outForegroundPath')
      .writeAsBytesSync(img.encodePng(fg), flush: true);

  stdout.writeln(
    'Wrote $_outFullPath and $_outForegroundPath (${_canvasSize}x$_canvasSize, '
    '${(100 * _widthFill).toStringAsFixed(0)}% logo width).',
  );
}
