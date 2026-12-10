import 'dart:js_interop';
import 'dart:typed_data';

@JS('Blob')
extension type _JSBlob._(JSObject _) implements JSObject {
  external factory _JSBlob(JSArray<JSAny> parts);
}

@JS('URL.createObjectURL')
external String _createObjectURL(_JSBlob blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectURL(String url);

@JS('document.createElement')
external _JSAnchorElement _createElement(String tag);

extension type _JSAnchorElement._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
}

Future<String?> openOrDownloadFile({
  required Uint8List bytes,
  required String fileName,
}) async {
  try {
    final jsArray = <JSAny>[bytes.toJS].toJS;
    final blob = _JSBlob(jsArray);
    final url = _createObjectURL(blob);
    final anchor = _createElement('a')
      ..href = url
      ..download = fileName;
    anchor.click();
    _revokeObjectURL(url);
    return null;
  } catch (error) {
    return 'Download failed: $error';
  }
}
