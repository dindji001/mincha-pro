import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../utils/app_constants.dart';

class PropertyVideoUploadService {
  static String _guessMime(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.mov')) return 'video/quicktime';
    if (lower.endsWith('.mkv')) return 'video/x-matroska';
    return 'video/mp4';
  }

  static Future<void> uploadPropertyVideo({
    required String token,
    required int propertyId,
    required File videoFile,
  }) async {
    final filename = videoFile.path.split('/').last;
    final mime = _guessMime(videoFile.path);
    final size = await videoFile.length();

    print(
      '[PropertyVideoUpload] init propertyId=$propertyId filename=$filename mime=$mime size=$size',
    );

    final initUrl = Uri.parse(
      '${Config.apiUrl}api/property/$propertyId/videos/init',
    );

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      'x-access-token': token,
    };

    final initRes = await http
        .post(
          initUrl,
          headers: headers,
          body: jsonEncode({'filename': filename, 'mime': mime, 'size': size}),
        )
        .timeout(const Duration(seconds: 30));

    print(
      '[PropertyVideoUpload] init response HTTP ${initRes.statusCode}: ${initRes.body}',
    );

    if (initRes.statusCode != 200) {
      throw Exception(
        'Init upload failed (HTTP ${initRes.statusCode}): ${initRes.body}',
      );
    }

    final initData = jsonDecode(initRes.body);
    final upload = initData is Map<String, dynamic> ? initData['upload'] : null;
    final videoId =
        initData is Map<String, dynamic> ? initData['videoId'] : null;
    if (upload is! Map<String, dynamic> || videoId == null) {
      throw Exception('Init upload response invalid');
    }

    final uploadUrl = upload['url']?.toString();
    final uploadHeadersRaw = upload['headers'];
    if (uploadUrl == null || uploadUrl.isEmpty) {
      throw Exception('Upload URL missing');
    }

    print('[PropertyVideoUpload] uploadUrl=$uploadUrl');

    final uploadHeaders = <String, String>{};
    if (uploadHeadersRaw is Map) {
      for (final entry in uploadHeadersRaw.entries) {
        final k = entry.key?.toString();
        final v = entry.value?.toString();
        if (k != null && v != null) {
          uploadHeaders[k] = v;
        }
      }
    }

    // Ensure common S3 headers are present if they were returned by the backend
    // Some pre-signed URLs require x-amz-acl to be explicitly sent.
    if (!uploadHeaders.containsKey('x-amz-acl') && uploadHeadersRaw is Map && uploadHeadersRaw.containsKey('x-amz-acl')) {
       uploadHeaders['x-amz-acl'] = uploadHeadersRaw['x-amz-acl'].toString();
    }

    final putReq = http.StreamedRequest('PUT', Uri.parse(uploadUrl));
    putReq.headers.addAll(uploadHeaders);
    if (!putReq.headers.containsKey('Content-Type')) {
      putReq.headers['Content-Type'] = mime;
    }
    putReq.contentLength = size;

    print(
      '[PropertyVideoUpload] PUT starting headers=${putReq.headers} contentLength=${putReq.contentLength}',
    );

    // Important: start the request (attach consumer) BEFORE streaming bytes into the sink.
    final putResFuture = putReq.send().timeout(const Duration(minutes: 20));
    print('[PropertyVideoUpload] PUT streaming file...');
    await putReq.sink.addStream(videoFile.openRead());
    await putReq.sink.close();
    print('[PropertyVideoUpload] PUT stream closed, awaiting response...');

    final putRes = await putResFuture;

    print('[PropertyVideoUpload] PUT done HTTP ${putRes.statusCode}');
    if (putRes.statusCode < 200 || putRes.statusCode >= 300) {
      final body = await putRes.stream.bytesToString();
      throw Exception('Upload PUT failed (HTTP ${putRes.statusCode}): $body');
    }

    final completeUrl = Uri.parse(
      '${Config.apiUrl}api/property/$propertyId/videos/$videoId/complete',
    );

    print('[PropertyVideoUpload] complete POST $completeUrl');

    final completeRes = await http
        .post(completeUrl, headers: headers)
        .timeout(const Duration(seconds: 30));

    print(
      '[PropertyVideoUpload] complete response HTTP ${completeRes.statusCode}: ${completeRes.body}',
    );

    if (completeRes.statusCode != 200) {
      throw Exception(
        'Complete upload failed (HTTP ${completeRes.statusCode}): ${completeRes.body}',
      );
    }

    print('[PropertyVideoUpload] DONE propertyId=$propertyId videoId=$videoId');
  }
}
