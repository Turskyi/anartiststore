import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

final Dio _imageDio = Dio();

Future<Uint8List> loadImageBytes(
  String url, {
  required void Function(int cumulativeBytesLoaded, int? expectedTotalBytes)
  onProgress,
}) async {
  final Response<List<int>> response = await _imageDio.get<List<int>>(
    url,
    options: Options(responseType: ResponseType.bytes),
    onReceiveProgress: (int cumulativeBytesLoaded, int expectedTotalBytes) {
      onProgress(
        cumulativeBytesLoaded,
        expectedTotalBytes > 0 ? expectedTotalBytes : null,
      );
    },
  );
  final List<int>? responseBytes = response.data;
  if (responseBytes == null || responseBytes.isEmpty) {
    throw StateError('The image response was empty for $url.');
  }
  return Uint8List.fromList(responseBytes);
}
