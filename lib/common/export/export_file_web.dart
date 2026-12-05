import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../features/article/domain/export_result.dart';

Future<ExportResult> exportFile(String name, String contents) async {
  final blob = web.Blob(
    [contents.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  try {
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = name;
    web.document.body?.append(link);
    link.click();
    link.remove();
    await Future<void>.delayed(const Duration(seconds: 1));
  } finally {
    web.URL.revokeObjectURL(url);
  }
  return ExportDownloaded(name);
}
