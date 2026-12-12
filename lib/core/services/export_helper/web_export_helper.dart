import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'export_helper.dart';

class WebExportHelper implements ExportHelper {
  @override
  Future<bool> downloadJson(String jsonString, String fileName) async {
    final bytes = utf8.encode(jsonString);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.document.createElement('a') as html.AnchorElement
      ..href = url
      ..style.display = 'none'
      ..download = fileName;
    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
    return true;
  }

  @override
  Future<void> shareFile(
    String content,
    String fileName,
    String subject,
    String text,
  ) async {
    await downloadJson(content, fileName);
  }
}

ExportHelper getExportHelper() => WebExportHelper();
