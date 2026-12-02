
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_colors.dart';

class ImageUploadService {
  final ImagePicker _imagePicker = ImagePicker();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Select an image from Photos.
  Future<File?> pickFromPhotos({
    required String title,
  }) async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
    );

    if (image == null) return null;

    return _cropImage(image.path, title);
  }
  
  // Select an image using the iPhone's Files browser.
  Future<File?> pickFromFiles({
    required String title,
  }) async {
    final image = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'heic',
        'heif',
        'webp',
      ],
    );

    if (image == null) return null;

    return _cropImage(image.xFile.path, title);
  }

  // Crop to a square and compress the result.
  Future<File?> _cropImage(
    String sourcePath,
    String title,
  ) async {
    final croppedImage = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      aspectRatio: const CropAspectRatio(
        ratioX: 1,
        ratioY: 1,
      ),
      maxWidth: 1024,
      maxHeight: 1024,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          toolbarColor: AppColors.navy,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          aspectRatioPresets: [
            CropAspectRatioPreset.square,
          ],
        ),
        IOSUiSettings(
          title: title,
          aspectRatioPickerButtonHidden: true,
        ),
      ],
    );

    if (croppedImage == null) return null;

    return File(croppedImage.path);

  }

  // Upload the cropped image to the user's folder.
  Future<String> uploadImage({
    required File image,
    required String imageType,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('No user is currently signed in.');
    }

    if (imageType != 'avatar' && imageType != 'boat') {
      throw ArgumentError('Invalid image type.');
    }

    final fileSize = await image.length();

    if (fileSize > 5 * 1024 * 1024) {
      throw Exception('Image must be smaller than 5 MB.');
    }

    final reference = _storage
        .ref()
        .child('users/${user.uid}/$imageType.jpg');

    await reference.putFile(
      image,
      SettableMetadata(
        contentType: 'image/jpeg',
      ),
    );

    return await reference.getDownloadURL();
  }
    // Delete an existing image from the user's Storage folder.
  Future<void> deleteImage({
    required String imageType,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('No user is currently signed in.');
    }

    if (imageType != 'avatar' && imageType != 'boat') {
      throw ArgumentError('Invalid image type.');
    }

    final reference = _storage
        .ref()
        .child('users/${user.uid}/$imageType.jpg');

    try {
      await reference.delete();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') {
        rethrow;
      }
    }
  }
}
