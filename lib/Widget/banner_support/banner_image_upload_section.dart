import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_theme.dart';

class BannerImageUploadSection extends StatelessWidget {
  final File? imageFile;
  final double aspectRatio;
  final String aspectRatioLabel;
  final String errorMessage;
  final VoidCallback onPickImage;
  final VoidCallback onReplaceImage;
  final VoidCallback onCropAgain;
  final VoidCallback onRemoveImage;

  const BannerImageUploadSection({
    super.key,
    required this.imageFile,
    required this.aspectRatio,
    required this.aspectRatioLabel,
    required this.errorMessage,
    required this.onPickImage,
    required this.onReplaceImage,
    required this.onCropAgain,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasImage = imageFile != null && imageFile!.existsSync();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hasImage)
          GestureDetector(
            onTap: onPickImage,
            child: DottedBorder(
              options: RoundedRectDottedBorderOptions(
                dashPattern: const [6, 4],
                strokeWidth: 1.4,
                radius: const Radius.circular(12),
                color: errorMessage.isNotEmpty
                    ? AppTheme.redColor
                    : AppTheme.primaryDeepBlue.withValues(alpha: 0.45),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.greyBg50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppTheme.blueLightBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: AppTheme.primaryDeepBlue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upload Banner Image',
                            style: AppFonts.semiBoldText.copyWith(
                              fontSize: 13.5,
                              color: AppTheme.secondaryColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '(JPG / PNG) • Max 2 MB • Ratio $aspectRatioLabel',
                            style: AppFonts.regularText.copyWith(
                              fontSize: 11.5,
                              color: AppTheme.hintTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.upload_rounded,
                      color: AppTheme.primaryDeepBlue,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.whiteColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.fieldBorderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: AspectRatio(
                    aspectRatio: aspectRatio,
                    child: Image.file(
                      imageFile!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCropAgain,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryDeepBlue,
                          side: BorderSide(
                            color: AppTheme.primaryDeepBlue.withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.crop_rounded, size: 16),
                        label: Text(
                          'Crop',
                          style: AppFonts.mediumText.copyWith(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onReplaceImage,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.secondaryColor,
                          side: BorderSide(color: AppTheme.fieldBorderColor),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                        label: Text(
                          'Replace',
                          style: AppFonts.mediumText.copyWith(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: onRemoveImage,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.redColor,
                        side: BorderSide(
                          color: AppTheme.redColor.withValues(alpha: 0.35),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Icon(Icons.delete_outline_rounded, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (errorMessage.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            errorMessage,
            style: AppFonts.regularText.copyWith(
              fontSize: 11.5,
              color: AppTheme.redTextColor,
            ),
          ),
        ],
      ],
    );
  }
}

