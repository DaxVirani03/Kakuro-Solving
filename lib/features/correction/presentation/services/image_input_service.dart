import 'dart:typed_data';

import 'image_input_service_stub.dart'
    if (dart.library.html) 'image_input_service_web.dart';

class PickedImage {
  const PickedImage({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

abstract class ImageInputService {
  Future<PickedImage?> pickImage();
}

ImageInputService createImageInputService() => createPlatformImageInputService();
