import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config.dart';

class UploadFailure implements Exception {
  final String message;
  UploadFailure(this.message);
}

/// Picks a photo from the gallery and uploads it to Cloudinary.
/// We keep only the returned link (URL) in Firestore.
class CloudinaryService {
  final ImagePicker _picker = ImagePicker();

  /// Returns null if the user cancels.
  Future<XFile?> pick() =>
      _picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 80);

  Future<String> upload(XFile file) async {
    if (CloudinaryConfig.cloudName.startsWith('YOUR_')) {
      throw UploadFailure('Add your Cloudinary details in lib/config.dart first.');
    }
    final uri = Uri.parse('https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload');
    try {
      final req = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
        ..files.add(http.MultipartFile.fromBytes('file', await file.readAsBytes(), filename: file.name));
      final streamed = await req.send().timeout(const Duration(seconds: 40));
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode != 200) {
        throw UploadFailure('Upload failed (${res.statusCode}). Check your Cloudinary name and preset.');
      }
      final url = (jsonDecode(res.body) as Map<String, dynamic>)['secure_url'] as String?;
      if (url == null) throw UploadFailure('Upload failed. Try again.');
      return url;
    } on UploadFailure {
      rethrow;
    } catch (_) {
      throw UploadFailure('No internet, or the upload took too long. Try again.');
    }
  }
}
