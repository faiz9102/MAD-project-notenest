import 'dart:io';
import 'dart:typed_data';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<String?> openOrDownloadFile({
  required Uint8List bytes,
  required String fileName,
}) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final safeName = fileName.replaceAll(RegExp(r'[^\w.\- ]'), '_');
    final file = File('${dir.path}${Platform.pathSeparator}$safeName');
    await file.writeAsBytes(bytes, flush: true);
    final result = await OpenFilex.open(file.path);
    if (result.type == ResultType.done) {
      return null;
    }
    return result.message.isNotEmpty ? result.message : 'Saved to ${file.path}';
  } catch (error) {
    return 'Could not open file: $error';
  }
}
