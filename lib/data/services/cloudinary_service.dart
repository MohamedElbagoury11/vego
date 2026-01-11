import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  final String cloudName;
  final String apiKey;
  final String apiSecret;
  final String? uploadPreset; // Optional: for unsigned uploads

  CloudinaryService({
    required this.cloudName,
    required this.apiKey,
    required this.apiSecret,
    this.uploadPreset,
  });

  /// Upload an image file to Cloudinary
  /// Returns the secure URL of the uploaded image
  Future<String> uploadImage(File imageFile, {String? folder}) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', uri);

      // If upload preset is provided, use unsigned upload (simpler)
      if (uploadPreset != null && uploadPreset!.isNotEmpty) {
        request.fields['upload_preset'] = uploadPreset!;
        if (folder != null && folder.isNotEmpty) {
          request.fields['folder'] = folder;
        }
      } else {
        // Use signed upload with API credentials
        final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
        request.fields['api_key'] = apiKey;
        request.fields['timestamp'] = timestamp;

        if (folder != null && folder.isNotEmpty) {
          request.fields['folder'] = folder;
        }

        // Generate signature (must be done after all fields are set)
        final signature = _generateSignature(request.fields);
        request.fields['signature'] = signature;
      }

      // Add the image file
      final fileStream = http.ByteStream(imageFile.openRead());
      final fileLength = await imageFile.length();
      final multipartFile = http.MultipartFile(
        'file',
        fileStream,
        fileLength,
        filename: imageFile.path.split(Platform.pathSeparator).last,
      );
      request.files.add(multipartFile);

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body) as Map<String, dynamic>;
        return responseData['secure_url'] as String? ?? 
               responseData['url'] as String? ?? 
               '';
      } else {
        throw Exception(
          'Failed to upload image: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error uploading image to Cloudinary: $e');
    }
  }

  /// Generate signature for Cloudinary API authentication
  String _generateSignature(Map<String, String> params) {
    // Remove signature and file from params for signing
    final paramsToSign = Map<String, String>.from(params);
    paramsToSign.remove('file');
    paramsToSign.remove('signature');

    // Sort parameters by key
    final sortedKeys = paramsToSign.keys.toList()..sort();
    final signatureString = sortedKeys
        .map((key) => '$key=${paramsToSign[key]}')
        .join('&');
    
    // Append API secret
    final signatureData = '$signatureString$apiSecret';
    
    // Generate SHA1 hash
    final bytes = utf8.encode(signatureData);
    final digest = sha1.convert(bytes);
    return digest.toString();
  }

  /// Delete an image from Cloudinary using its public ID
  Future<void> deleteImage(String publicId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final signature = _generateSignature({
        'public_id': publicId,
        'timestamp': timestamp,
      });

      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/destroy',
      );

      final response = await http.post(
        uri,
        body: {
          'public_id': publicId,
          'timestamp': timestamp,
          'api_key': apiKey,
          'signature': signature,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to delete image: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error deleting image from Cloudinary: $e');
    }
  }
}
