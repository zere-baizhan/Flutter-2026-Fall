import 'dart:io';

import 'package:image_picker/image_picker.dart';

abstract interface class PhotoStore {
  /// Opens the camera. null → the nurse changed their mind.
  /// Throws PlatformException when the camera is not allowed.
  Future<String?> take();

  /// null → taken on another phone, or deleted.
  Future<File?> find(String name);
}

class CameraPhotoStore implements PhotoStore {
  CameraPhotoStore(this._directory);

  final Future<Directory> Function() _directory;
  final _picker = ImagePicker();

  @override
  Future<String?> take() async {
    final shot = await _picker.pickImage(
      source: _picker.supportsImageSource(ImageSource.camera)
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (shot == null) return null;
    // The picker's file is temporary: the system may delete it any time.
    final name = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await shot.saveTo('${(await _directory()).path}/$name');
    return name;
  }

  @override
  Future<File?> find(String name) async {
    final file = File('${(await _directory()).path}/$name');
    return await file.exists() ? file : null;
  }
}

/// No camera: for tests and for a demo in the browser.
class FakePhotoStore implements PhotoStore {
  @override
  Future<String?> take() async => 'fake-photo.jpg';

  @override
  Future<File?> find(String name) async => null;
}
