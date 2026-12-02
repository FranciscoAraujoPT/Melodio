import 'dart:typed_data';

import 'package:mime_type/mime_type.dart';

import '/backend/api/api_client.dart';

/// Uploads [data] to [path] (e.g. 'users/{uid}/uploads/123.png') and returns
/// its public URL, or null if the upload failed.
Future<String?> uploadData(String path, Uint8List data, {String? contentType}) async {
  try {
    final encoded = path.split('/').map(Uri.encodeComponent).join('/');
    final json = await ApiClient.instance.putBytes(
      '/v1/files/$encoded',
      data,
      contentType ?? mime(path) ?? 'application/octet-stream',
    ) as Map<String, dynamic>;
    return json['url'] as String?;
  } catch (e) {
    print('Upload of $path failed: $e');
    return null;
  }
}

/// Storage path of a URL returned by [uploadData], or null if it is not one.
String? storagePathFromUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  const marker = '/v1/files/';
  final i = uri.path.indexOf(marker);
  if (i < 0) return null;
  return Uri.decodeComponent(uri.path.substring(i + marker.length));
}

/// Deletes a file previously uploaded with [uploadData], given its URL.
/// Returns false if the URL isn't one of ours or the delete failed.
Future<bool> deleteFileByUrl(String url) async {
  final path = storagePathFromUrl(url);
  if (path == null) return false;
  try {
    final encoded = path.split('/').map(Uri.encodeComponent).join('/');
    await ApiClient.instance.request('DELETE', '/v1/files/$encoded');
    return true;
  } catch (e) {
    print('Delete of $url failed: $e');
    return false;
  }
}
