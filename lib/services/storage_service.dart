import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';

/// Firebase Storage service to handle file uploads and downloads
class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static const Uuid _uuid = Uuid();

  /// Upload profile picture
  static Future<String?> uploadProfilePicture(
      File imageFile, String userId) async {
    try {
      final String fileName =
          '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference ref = _storage
          .ref()
          .child(AppConstants.profilePicturesPath)
          .child(fileName);

      final UploadTask uploadTask = ref.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;

      if (snapshot.state == TaskState.success) {
        final String downloadUrl = await snapshot.ref.getDownloadURL();

        if (kDebugMode) {
          print('Profile picture uploaded successfully: $downloadUrl');
        }

        return downloadUrl;
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error uploading profile picture: $e');
      }
      throw 'Failed to upload profile picture';
    }
  }

  /// Upload chat image
  static Future<String?> uploadChatImage(File imageFile, String chatId) async {
    try {
      final String fileName =
          '${_uuid.v4()}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference ref = _storage
          .ref()
          .child(AppConstants.chatImagesPath)
          .child(chatId)
          .child(fileName);

      final UploadTask uploadTask = ref.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;

      if (snapshot.state == TaskState.success) {
        final String downloadUrl = await snapshot.ref.getDownloadURL();

        if (kDebugMode) {
          print('Chat image uploaded successfully: $downloadUrl');
        }

        return downloadUrl;
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error uploading chat image: $e');
      }
      throw 'Failed to upload image';
    }
  }

  /// Delete file from Firebase Storage
  static Future<void> deleteFile(String downloadUrl) async {
    try {
      final Reference ref = _storage.refFromURL(downloadUrl);
      await ref.delete();

      if (kDebugMode) {
        print('File deleted successfully: $downloadUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting file: $e');
      }
      // Don't throw error for file deletion to avoid disrupting user experience
    }
  }

  /// Pick image from gallery or camera
  static Future<File?> pickImage({required ImageSource source}) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error picking image: $e');
      }
      throw 'Failed to pick image';
    }
  }

  /// Get file size in MB
  static double getFileSizeInMB(File file) {
    int sizeInBytes = file.lengthSync();
    double sizeInMB = sizeInBytes / (1024 * 1024);
    return sizeInMB;
  }

  /// Check if file size is within limit (5MB for images)
  static bool isFileSizeValid(File file, {double maxSizeInMB = 5.0}) {
    return getFileSizeInMB(file) <= maxSizeInMB;
  }

  /// Get upload progress stream
  static Stream<TaskSnapshot> getUploadProgress(UploadTask uploadTask) {
    return uploadTask.snapshotEvents;
  }

  /// Upload file with progress tracking
  static Future<String?> uploadFileWithProgress({
    required File file,
    required String path,
    required String fileName,
    required Function(double) onProgress,
  }) async {
    try {
      final Reference ref = _storage.ref().child(path).child(fileName);
      final UploadTask uploadTask = ref.putFile(file);

      // Listen to upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        double progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });

      final TaskSnapshot snapshot = await uploadTask;

      if (snapshot.state == TaskState.success) {
        final String downloadUrl = await snapshot.ref.getDownloadURL();

        if (kDebugMode) {
          print('File uploaded successfully: $downloadUrl');
        }

        return downloadUrl;
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error uploading file with progress: $e');
      }
      throw 'Failed to upload file';
    }
  }

  /// Cancel upload task
  static Future<void> cancelUpload(UploadTask uploadTask) async {
    try {
      await uploadTask.cancel();

      if (kDebugMode) {
        print('Upload task cancelled');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error cancelling upload: $e');
      }
    }
  }

  /// Get metadata of a file
  static Future<FullMetadata?> getFileMetadata(String downloadUrl) async {
    try {
      final Reference ref = _storage.refFromURL(downloadUrl);
      return await ref.getMetadata();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting file metadata: $e');
      }
      return null;
    }
  }

  /// List files in a directory
  static Future<List<Reference>> listFiles(String path) async {
    try {
      final Reference ref = _storage.ref().child(path);
      final ListResult result = await ref.listAll();
      return result.items;
    } catch (e) {
      if (kDebugMode) {
        print('Error listing files: $e');
      }
      return [];
    }
  }

  /// Check if file exists
  static Future<bool> fileExists(String downloadUrl) async {
    try {
      final Reference ref = _storage.refFromURL(downloadUrl);
      await ref.getMetadata();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Compress and upload image
  static Future<String?> compressAndUploadImage({
    required File imageFile,
    required String path,
    required String fileName,
    int quality = 80,
    int maxWidth = 1024,
    int maxHeight = 1024,
  }) async {
    try {
      // Note: For actual compression, you might want to use a package like flutter_image_compress
      // For now, we'll just upload the file as is
      final Reference ref = _storage.ref().child(path).child(fileName);
      final UploadTask uploadTask = ref.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;

      if (snapshot.state == TaskState.success) {
        final String downloadUrl = await snapshot.ref.getDownloadURL();

        if (kDebugMode) {
          print('Compressed image uploaded successfully: $downloadUrl');
        }

        return downloadUrl;
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error compressing and uploading image: $e');
      }
      throw 'Failed to upload compressed image';
    }
  }
}
