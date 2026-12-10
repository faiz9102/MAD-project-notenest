import 'dart:typed_data';

import 'file_opener_stub.dart'
    if (dart.library.io) 'file_opener_io.dart'
    if (dart.library.js_interop) 'file_opener_web.dart'
    as impl;

/// Opens a file on mobile/desktop via `open_filex` after saving to documents
/// directory, or triggers a browser download on web.
Future<String?> openOrDownloadFile({
  required Uint8List bytes,
  required String fileName,
}) => impl.openOrDownloadFile(bytes: bytes, fileName: fileName);
