import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  ExportService._();

  static Future<void> shareJsonBackup(Map<String, dynamic> data) async {
    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/elora_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(data));
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'ELORA Personal Growth Backup',
      text: 'My ELORA habit and growth backup',
    );
  }

  static Future<void> shareTextSummary(String text, {String? subject}) async {
    await Share.share(text, subject: subject);
  }

  static Future<File?> captureWidgetToPng(GlobalKey boundaryKey,
      {String filename = 'elora_share.png'}) async {
    final context = boundaryKey.currentContext;
    if (context == null) return null;
    final boundary =
        context.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file;
  }

  static Future<bool> shareWidgetImage(
    GlobalKey boundaryKey, {
    required String filename,
    required String text,
  }) async {
    final file = await captureWidgetToPng(boundaryKey, filename: filename);
    if (file == null) return false;
    await Share.shareXFiles([XFile(file.path)], text: text);
    return true;
  }
}
