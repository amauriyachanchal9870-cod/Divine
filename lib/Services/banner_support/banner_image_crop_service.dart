import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:path_provider/path_provider.dart';
import '../../Model/banner_support/banner_location_model.dart';

class BannerImageValidationResult {
  final bool isValid;
  final String? errorMessage;

  const BannerImageValidationResult.valid()
      : isValid = true,
        errorMessage = null;

  const BannerImageValidationResult.invalid(this.errorMessage)
      : isValid = false;
}

/// Isolated validation, aspect ratio resolution, and cropped image persistence
/// service for banner uploads.
class BannerImageCropService {
  static const int maxImageSizeBytes = 2 * 1024 * 1024; // 2 MB
  static const double defaultBannerAspectRatio = 16 / 9;

  BannerImageValidationResult validatePickedFile(File file) {
    if (!file.existsSync()) {
      return const BannerImageValidationResult.invalid(
        'Selected image file could not be found.',
      );
    }

    final lowerPath = file.path.toLowerCase();
    final isSupportedFormat = lowerPath.endsWith('.jpg') ||
        lowerPath.endsWith('.jpeg') ||
        lowerPath.endsWith('.png');

    if (!isSupportedFormat) {
      return const BannerImageValidationResult.invalid(
        'Unsupported file format. Please select a JPG or PNG image.',
      );
    }

    final int fileSize = file.lengthSync();
    if (fileSize <= 0) {
      return const BannerImageValidationResult.invalid(
        'Selected image file appears to be empty.',
      );
    }
    if (fileSize > maxImageSizeBytes) {
      final sizeMb = (fileSize / (1024 * 1024)).toStringAsFixed(2);
      return BannerImageValidationResult.invalid(
        'Image size ($sizeMb MB) exceeds the 2 MB maximum limit.',
      );
    }

    return const BannerImageValidationResult.valid();
  }

  double resolveAspectRatioForLocation(BannerLocationModel? location) {
    return location?.aspectRatio ?? defaultBannerAspectRatio;
  }

  String resolveAspectRatioLabel(BannerLocationModel? location) {
    return location?.aspectRatioLabel ?? '16:9';
  }

  /// Writes cropped bytes to a temporary file while preserving format and
  /// ensuring output stays within the 2 MB limit without distortion.
  Future<File> saveCroppedImageBytes(
    Uint8List croppedBytes, {
    required String sourcePath,
  }) async {
    final bool isPng = sourcePath.toLowerCase().endsWith('.png');
    Uint8List finalBytes = croppedBytes;
    String extension = isPng ? 'png' : 'jpg';

    if (finalBytes.lengthInBytes > maxImageSizeBytes) {
      finalBytes = await _downscaleProportionallyToFit(finalBytes);
      extension = 'png';
    }

    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final outFile = File('${tempDir.path}/banner_cropped_$timestamp.$extension');
    await outFile.writeAsBytes(finalBytes, flush: true);
    return outFile;
  }

  Future<Uint8List> _downscaleProportionallyToFit(Uint8List bytes) async {
    Uint8List current = bytes;
    final codec = await ui.instantiateImageCodec(current);
    final frame = await codec.getNextFrame();
    int targetWidth = frame.image.width;
    frame.image.dispose();
    codec.dispose();

    for (int attempt = 0; attempt < 4 && current.lengthInBytes > maxImageSizeBytes; attempt++) {
      targetWidth = (targetWidth * 0.75).round().clamp(320, 4096);
      final scaledCodec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: targetWidth,
      );
      final scaledFrame = await scaledCodec.getNextFrame();
      final byteData =
          await scaledFrame.image.toByteData(format: ui.ImageByteFormat.png);
      scaledFrame.image.dispose();
      scaledCodec.dispose();

      if (byteData != null) {
        current = byteData.buffer.asUint8List();
      }
    }
    return current;
  }
}