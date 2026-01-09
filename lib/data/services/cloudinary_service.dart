// lib/data/services/cloudinary_service.dart

import 'package:cloudinary_public/cloudinary_public.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

class CloudinaryService {
  final CloudinaryPublic _cloudinary = CloudinaryPublic('duynzcgtm', 'inshape_upload', cache: false);

  // Function to upload IMAGES
  Future<String?> uploadImage(File file, {String? publicId}) async {
    try {
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(file.path, publicId: publicId, resourceType: CloudinaryResourceType.Image),
      );
      return response.secureUrl;
    } on CloudinaryException catch (e) {
      print("Cloudinary Error (Image): ${e.message}");
      return null;
    }
  }

  // ✅ NEW: Function to upload any FILE (PDF, DOC, etc.)
  Future<String?> uploadDocument(File file, {String? publicId}) async {
    try {
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          file.path,
          publicId: publicId,
          // 'raw' is used for non-image files like PDFs
          resourceType: CloudinaryResourceType.Raw,
        ),
      );
      // The URL for raw files might be in 'url' instead of 'secureUrl' depending on account settings
      return response.secureUrl;
    } on CloudinaryException catch (e) {
      print("Cloudinary Error (Document): ${e.message}");
      return null;
    }
  }
}
