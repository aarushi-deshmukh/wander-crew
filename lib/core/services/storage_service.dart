import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';

/// Firebase initialization + Storage upload service
class FirebaseService {
  FirebaseService._();

  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }

  static FirebaseStorage get storage => FirebaseStorage.instance;
}

/// Handles media compression + Firebase Storage uploads
class StorageService {
  StorageService._();

  static const _uuid = Uuid();
  static final _picker = ImagePicker();

  // ── Pick & Upload ─────────────────────────────────────────

  /// Pick image from gallery, compress, upload to Firebase, return URL
  static Future<String?> pickAndUploadImage({
    required String storagePath,
    int quality = 80,
    int maxWidth = 1080,
    void Function(double progress)? onProgress,
  }) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (picked == null) return null;

    return uploadFile(
      file: File(picked.path),
      storagePath: storagePath,
      quality: quality,
      maxWidth: maxWidth,
      onProgress: onProgress,
    );
  }

  /// Compress and upload a File to Firebase Storage
  static Future<String?> uploadFile({
    required File file,
    required String storagePath,
    int quality = 80,
    int maxWidth = 1080,
    void Function(double progress)? onProgress,
  }) async {
    try {
      // Compress image
      final compressedFile = await _compressImage(
        file: file,
        quality: quality,
        maxWidth: maxWidth,
      );

      final fileName = '${_uuid.v4()}.jpg';
      final ref = FirebaseService.storage.ref('$storagePath/$fileName');

      final uploadTask = ref.putFile(compressedFile ?? file);

      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((snapshot) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        });
      }

      await uploadTask;
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      return null;
    }
  }

  /// Upload multiple images and return list of URLs
  static Future<List<String>> uploadMultipleImages({
    required List<File> files,
    required String storagePath,
    void Function(int completed, int total)? onProgress,
  }) async {
    final urls = <String>[];
    for (var i = 0; i < files.length; i++) {
      final url = await uploadFile(file: files[i], storagePath: storagePath);
      if (url != null) urls.add(url);
      onProgress?.call(i + 1, files.length);
    }
    return urls;
  }

  /// Delete a file from Firebase Storage by URL
  static Future<void> deleteFile(String url) async {
    try {
      final ref = FirebaseService.storage.refFromURL(url);
      await ref.delete();
    } catch (_) {}
  }

  // ── Compression ───────────────────────────────────────────

  static Future<File?> _compressImage({
    required File file,
    int quality = 80,
    int maxWidth = 1080,
  }) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath = '${dir.path}/${_uuid.v4()}.jpg';

      final result = await FlutterImageCompress.compressAndGetFile(
        file.path,
        targetPath,
        quality: quality,
        minWidth: 100,
        minHeight: 100,
      );
      return result != null ? File(result.path) : null;
    } catch (_) {
      return null;
    }
  }

  // ── Storage Path Builders ─────────────────────────────────

  static String profileAvatarPath(String userId) =>
      '${AppConfig.storageProfilePath}/$userId/avatar';

  static String tripCoverPath(String tripId) =>
      '${AppConfig.storageTripCoversPath}/$tripId';

  static String postMediaPath(String tripId, String postId) =>
      '${AppConfig.storagePostsPath}/$tripId/$postId';

  static String storyPath(String tripId, String userId) =>
      '${AppConfig.storageStoriesPath}/$tripId/$userId';

  static String vaultPath(String tripId) =>
      '${AppConfig.storageVaultPath}/$tripId';
}
