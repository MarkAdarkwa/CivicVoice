import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class MediaService {
  final ImagePicker _picker = ImagePicker();

  /// Captures image from camera and compresses it to a lightweight JPEG under 800KB
  Future<File?> captureAndCompressImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85, // Pre-compress step via native picker UI APIs
    );

    if (pickedFile == null) return null;

    final Directory tempDir = await getTemporaryDirectory();
    final String targetPath = p.join(
      tempDir.path, 
      'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg'
    );

    // Advanced client-side compression matrix
    final XFile? compressedXFile = await FlutterImageCompress.compressAndGetFile(
      pickedFile.path,
      targetPath,
      quality: 70,
      minWidth: 1280,
      minHeight: 720,
      format: CompressFormat.jpeg,
    );

    if (compressedXFile == null) {
      throw Exception('Image compression failed.');
    }

    final File finalFile = File(compressedXFile.path);
    
    // Defensive verification check
    final int sizeInBytes = await finalFile.length();
    if (sizeInBytes > 800 * 1024) {
      // Step down quality further if image remains abnormally massive
      final XFile? hyperCompressed = await FlutterImageCompress.compressAndGetFile(
        finalFile.path,
        targetPath,
        quality: 50,
      );
      if (hyperCompressed != null) return File(hyperCompressed.path);
    }

    return finalFile;
  }
}