import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../features/article/domain/export_result.dart';

Future<ExportResult> exportFile(String name, String contents) async {
  final directory =
      await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
  await directory.create(recursive: true);
  final file = File('${directory.path}${Platform.pathSeparator}$name');
  await file.writeAsString(contents, flush: true);
  return ExportSaved(file.path);
}
