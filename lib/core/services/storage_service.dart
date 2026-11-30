import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

/// Service for picking and uploading images to Firebase Storage
class StorageService {
  final FirebaseStorage _storage;
  final ImagePicker _picker;

  StorageService({
    FirebaseStorage? storage,
    ImagePicker? picker,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _picker = picker ?? ImagePicker();

  /// Pick an image from gallery or camera
  Future<XFile?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      return pickedFile;
    } catch (e) {
      return null;
    }
  }

  /// Uploads a profile image to `profile_images/{userId}/{imageId}.jpg`
  Future<String> uploadProfileImage({
    required String userId,
    required XFile imageFile,
  }) async {
    final String imageId = const Uuid().v4();
    final Reference ref = _storage
        .ref()
        .child('profile_images')
        .child(userId)
        .child('$imageId.jpg');

    final Uint8List bytes = await imageFile
        .readAsBytes()
        .timeout(const Duration(seconds: 30), onTimeout: () {
      throw TimeoutException('Reading the selected image timed out.');
    });
    if (bytes.lengthInBytes >= 5 * 1024 * 1024) {
      throw StateError('The selected image must be smaller than 5 MB.');
    }

    final String? mimeType = imageFile.mimeType;
    final SettableMetadata metadata = SettableMetadata(
      contentType:
          mimeType != null && mimeType.startsWith('image/')
              ? mimeType
              : 'image/jpeg',
      customMetadata: {'uploadedBy': userId},
    );

    final UploadTask uploadTask = ref.putData(bytes, metadata);
    late final TaskSnapshot snapshot;
    try {
      snapshot = await uploadTask.timeout(const Duration(seconds: 60));
    } on TimeoutException {
      await uploadTask.cancel();
      throw TimeoutException(
        'Uploading the photo to Firebase Storage timed out. Check your connection, Firebase Storage bucket, and deployed Storage rules.',
      );
    }

    return snapshot.ref.getDownloadURL().timeout(
          const Duration(seconds: 30),
          onTimeout: () => throw TimeoutException(
            'The photo uploaded, but Firebase Storage did not return its download URL.',
          ),
        );
  }

  /// Deletes a file from storage by its download URL
  Future<bool> deleteFileByUrl(String url) async {
    try {
      final Reference ref = _storage.refFromURL(url);
      await ref.delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}
