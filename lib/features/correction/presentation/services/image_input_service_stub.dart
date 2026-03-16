import 'image_input_service.dart';

ImageInputService createPlatformImageInputService() => _UnsupportedImageInputService();

class _UnsupportedImageInputService implements ImageInputService {
  @override
  Future<PickedImage?> pickImage() {
    throw UnsupportedError('Image upload is only available on web in this build.');
  }
}
