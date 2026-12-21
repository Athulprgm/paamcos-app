import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

import '../config/app_env.dart';
import '../errors/app_exception.dart';

/// Image picker + 1:1 square cropper + `<= 5MB` JPG/PNG/WebP validator used
/// for agent / downline profile photos.
class ImageUploadHelper {
  ImageUploadHelper._();

  static const int maxBytes = AppEnv.maxImageBytes;

  /// Picks an image from [source], crops it to a perfect square and returns
  /// the resulting file. Returns `null` when the user cancels.
  static Future<XFile?> pickSquareImage({
    ImageSource source = ImageSource.gallery,
  }) async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: source,
      maxWidth: 1400,
      maxHeight: 1400,
      imageQuality: 95,
    );
    if (picked == null) return null;

    final CroppedFile? cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 92,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Profile Photo',
          toolbarColor: const Color(0xFF0A0F2C),
          toolbarWidgetColor: const Color(0xFFD4AF37),
          lockAspectRatio: true,
          hideBottomControls: true,
        ),
        IOSUiSettings(
          title: 'Crop Profile Photo',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
        ),
      ],
    );
    if (cropped == null) return null;
    return XFile(cropped.path);
  }

  /// Throws [AppException.businessRule] when the file breaks the upload rules.
  static Future<void> validate(XFile file) async {
    final String ext = _extensionOf(file.path);
    if (!AppEnv.allowedImageExtensions.contains(ext)) {
      throw const AppException.businessRule(
        message: 'Only JPG, PNG or WebP images can be uploaded.',
      );
    }
    final int bytes = await file.length();
    if (bytes > maxBytes) {
      final double mb = bytes / (1024 * 1024);
      throw AppException.businessRule(
        message:
            'Image is ${mb.toStringAsFixed(1)} MB. Maximum allowed size is 5 MB.',
      );
    }
    if (bytes == 0) {
      throw const AppException.businessRule(
        message: 'The selected image is empty or corrupted.',
      );
    }
  }

  /// Pick + crop + validate in one call.
  static Future<XFile?> pickValidatedSquareImage({
    ImageSource source = ImageSource.gallery,
  }) async {
    final XFile? file = await pickSquareImage(source: source);
    if (file == null) return null;
    await validate(file);
    return file;
  }

  static String _extensionOf(String path) {
    final int idx = path.lastIndexOf('.');
    if (idx < 0) return '';
    return path.substring(idx).toLowerCase();
  }
}
