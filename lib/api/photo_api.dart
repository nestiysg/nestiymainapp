import 'dart:io';

import 'package:get/get.dart';

import 'api_client.dart';

/// Item and bill photos on nestiy.com (api/photos.php). Only their owner can load them.
class PhotoApi {
  ApiClient get _api => Get.find<ApiClient>();

  /// Uploads a photo and returns its ID, to save on an item ([kind] 'item') or a transaction ('bill').
  Future<String> upload(File file, {required String kind}) async {
    final r = await _api.upload('photos', 'upload', field: 'photo', file: file, fields: {'kind': kind});
    return r['photoId'] as String;
  }

  /// Headers to load a photo with (Image.network(url, headers: ...)).
  static Map<String, String> get headers => Get.find<ApiClient>().photoHeaders;
}
