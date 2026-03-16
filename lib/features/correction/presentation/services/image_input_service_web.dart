// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

import 'image_input_service.dart';

ImageInputService createPlatformImageInputService() => _WebImageInputService();

class _WebImageInputService implements ImageInputService {
  @override
  Future<PickedImage?> pickImage() async {
    final html.FileUploadInputElement input = html.FileUploadInputElement()
      ..accept = 'image/*';

    final Completer<PickedImage?> completer = Completer<PickedImage?>();

    input.onChange.first.then((_) {
      final html.File? file = input.files?.isNotEmpty == true ? input.files!.first : null;
      if (file == null) {
        if (!completer.isCompleted) {
          completer.complete(null);
        }
        return;
      }

      final html.FileReader reader = html.FileReader();
      reader.onError.first.then((_) {
        if (!completer.isCompleted) {
          completer.completeError(StateError('Failed to read selected file.'));
        }
      });
      reader.onLoad.first.then((_) {
        if (completer.isCompleted) {
          return;
        }

        final Object? result = reader.result;
        if (result is ByteBuffer) {
          completer.complete(PickedImage(name: file.name, bytes: Uint8List.view(result)));
          return;
        }
        if (result is Uint8List) {
          completer.complete(PickedImage(name: file.name, bytes: result));
          return;
        }

        completer.completeError(StateError('Unsupported browser file result type.'));
      });

      reader.readAsArrayBuffer(file);
    });

    input.click();
    return completer.future;
  }
}
