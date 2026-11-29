import 'package:image_picker/image_picker.dart';

/// Abstraction over picking a video from the user's photo library.
abstract class VideoPickerService {
  Future<String?> pickVideoFromLibrary();
}

class ImagePickerVideoService implements VideoPickerService {
  ImagePickerVideoService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pickVideoFromLibrary() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    return file?.path;
  }
}
