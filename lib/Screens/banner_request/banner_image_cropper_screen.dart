import 'dart:io';
import 'dart:typed_data';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import '../../Services/banner_support/banner_image_crop_service.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/helper.dart';

class BannerImageCropperScreen extends StatefulWidget {
  final File imageFile;
  final double aspectRatio;
  final String aspectRatioLabel;
  final String? locationName;
  final BannerImageCropService cropService;

  const BannerImageCropperScreen({
    super.key,
    required this.imageFile,
    required this.aspectRatio,
    required this.aspectRatioLabel,
    this.locationName,
    required this.cropService,
  });

  @override
  State<BannerImageCropperScreen> createState() =>
      _BannerImageCropperScreenState();
}

class _BannerImageCropperScreenState extends State<BannerImageCropperScreen> {
  final CropController _cropController = CropController();
  Uint8List? _imageBytes;
  bool _isReady = false;
  bool _isCropping = false;
  bool _canUndo = false;

  @override
  void initState() {
    super.initState();
    _loadBytes();
  }

  Future<void> _loadBytes() async {
    try {
      final bytes = await widget.imageFile.readAsBytes();
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      showSnackBar('Failed to load image for cropping.', false);
      Navigator.of(context).pop(null);
    }
  }

  Future<void> _handleCropResult(CropResult result) async {
    if (!mounted) return;
    switch (result) {
      case CropSuccess(:final croppedImage):
        try {
          final croppedFile = await widget.cropService.saveCroppedImageBytes(
            croppedImage,
            sourcePath: widget.imageFile.path,
          );
          if (!mounted) return;
          Navigator.of(context).pop(croppedFile);
        } catch (e) {
          if (!mounted) return;
          setState(() => _isCropping = false);
          showSnackBar('Could not save cropped image. Please try again.', false);
        }
      case CropFailure():
        setState(() => _isCropping = false);
        showSnackBar('Cropping failed. Please adjust the selection and retry.', false);
    }
  }

  void _resetCropper() {
    if (_imageBytes == null || _isCropping) return;
    _cropController.image = _imageBytes!;
    setState(() {
      _canUndo = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1116),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1116),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          tooltip: 'Cancel',
          onPressed: _isCropping ? null : () => Navigator.of(context).pop(null),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Crop Banner Image',
              style: AppFonts.semiBoldText.copyWith(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            Text(
              widget.locationName != null
                  ? '${widget.locationName} • Ratio ${widget.aspectRatioLabel}'
                  : 'Aspect Ratio ${widget.aspectRatioLabel}',
              style: AppFonts.regularText.copyWith(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          if (_canUndo)
            IconButton(
              icon: const Icon(Icons.undo_rounded, color: Colors.white),
              tooltip: 'Undo',
              onPressed: _isCropping ? null : () => _cropController.undo(),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: 'Reset',
            onPressed: _isCropping ? null : _resetCropper,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFF161B22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.pinch_outlined, color: Colors.white70, size: 15),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Pinch to zoom • Drag image to reposition • Drag corners to adjust',
                    style: AppFonts.regularText.copyWith(
                      color: Colors.white70,
                      fontSize: 11.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _imageBytes == null
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : Stack(
                    children: [
                      Crop(
                        image: _imageBytes!,
                        controller: _cropController,
                        aspectRatio: widget.aspectRatio,
                        initialRectBuilder: InitialRectBuilder.withSizeAndRatio(
                          size: 0.85,
                          aspectRatio: widget.aspectRatio,
                        ),
                        interactive: true,
                        fixCropRect: false,
                        willUpdateScale: (newScale) =>
                            newScale >= 0.4 && newScale <= 6.0,
                        baseColor: const Color(0xFF0E1116),
                        maskColor: Colors.black.withValues(alpha: 0.65),
                        radius: 6,
                        cornerDotBuilder: (size, edgeAlignment) =>
                            _WhatsAppCornerHandle(edgeAlignment: edgeAlignment),
                        overlayBuilder: (context, rect) =>
                            const _WhatsAppGridOverlay(),
                        progressIndicator: const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                        onHistoryChanged: (history) {
                          if (!mounted) return;
                          setState(() {
                            _canUndo = history.undoCount > 0;
                          });
                        },
                        onStatusChanged: (status) {
                          if (!mounted) return;
                          setState(() {
                            if (status == CropStatus.ready) {
                              _isReady = true;
                            }
                          });
                        },
                        onCropped: _handleCropResult,
                      ),
                      if (_isCropping)
                        Positioned.fill(
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.55),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Processing cropped image...',
                                    style: AppFonts.mediumText.copyWith(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFF161B22),
                border: Border(
                  top: BorderSide(color: Colors.white12),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isCropping
                          ? null
                          : () => Navigator.of(context).pop(null),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white30),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppFonts.semiBoldText.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: (!_isReady || _isCropping)
                          ? null
                          : () {
                              setState(() => _isCropping = true);
                              _cropController.crop();
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.progressGreen,
                        disabledBackgroundColor:
                            AppTheme.progressGreen.withValues(alpha: 0.45),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(
                        'Done',
                        style: AppFonts.semiBoldText.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhatsAppGridOverlay extends StatelessWidget {
  const _WhatsAppGridOverlay();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GridPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), borderPaint);

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 0.8;

    // 3x3 grid lines
    final thirdW = size.width / 3;
    final thirdH = size.height / 3;

    canvas.drawLine(Offset(thirdW, 0), Offset(thirdW, size.height), gridPaint);
    canvas.drawLine(
        Offset(thirdW * 2, 0), Offset(thirdW * 2, size.height), gridPaint);
    canvas.drawLine(Offset(0, thirdH), Offset(size.width, thirdH), gridPaint);
    canvas.drawLine(
        Offset(0, thirdH * 2), Offset(size.width, thirdH * 2), gridPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WhatsAppCornerHandle extends StatelessWidget {
  final EdgeAlignment edgeAlignment;

  const _WhatsAppCornerHandle({required this.edgeAlignment});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(color: Colors.transparent),
      child: CustomPaint(
        painter: _CornerBracketPainter(edgeAlignment),
      ),
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  final EdgeAlignment alignment;
  _CornerBracketPainter(this.alignment);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;
    const arm = 10.0;

    final path = Path();
    switch (alignment) {
      case EdgeAlignment.topLeft:
        path.moveTo(cx, cy + arm);
        path.lineTo(cx, cy);
        path.lineTo(cx + arm, cy);
        break;
      case EdgeAlignment.topRight:
        path.moveTo(cx - arm, cy);
        path.lineTo(cx, cy);
        path.lineTo(cx, cy + arm);
        break;
      case EdgeAlignment.bottomLeft:
        path.moveTo(cx, cy - arm);
        path.lineTo(cx, cy);
        path.lineTo(cx + arm, cy);
        break;
      case EdgeAlignment.bottomRight:
        path.moveTo(cx - arm, cy);
        path.lineTo(cx, cy);
        path.lineTo(cx, cy - arm);
        break;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CornerBracketPainter oldDelegate) =>
      oldDelegate.alignment != alignment;
}

