import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/camera_overlay_widget.dart';
import './widgets/document_detection_service.dart';
import './widgets/scanner_bottom_controls_widget.dart';
import './widgets/scanner_top_bar_widget.dart';
import 'widgets/camera_overlay_widget.dart';
import 'widgets/document_detection_service.dart';
import 'widgets/scanner_bottom_controls_widget.dart';
import 'widgets/scanner_top_bar_widget.dart';

class DocumentScannerScreen extends StatefulWidget {
  const DocumentScannerScreen({super.key});

  @override
  State<DocumentScannerScreen> createState() => _DocumentScannerScreenState();
}

class _DocumentScannerScreenState extends State<DocumentScannerScreen>
    with WidgetsBindingObserver {
  // Camera related variables
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;

  // Document detection
  final DocumentDetectionService _detectionService = DocumentDetectionService();
  bool _isDocumentDetected = false;
  Rect? _detectedBounds;

  // UI state
  String _selectedAspectRatio = 'auto';
  bool _isAutoCapture = false;
  bool _isBatchMode = false;
  int _batchCount = 0;
  String? _lastCapturedImage;
  bool _isCapturing = false;

  // Error handling
  String? _errorMessage;
  bool _showLowLightWarning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _listenToDetection();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _detectionService.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      if (!await _requestCameraPermission()) {
        setState(() {
          _errorMessage = 'कैमरा अनुमति आवश्यक है';
        });
        return;
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _errorMessage = 'कोई कैमरा उपलब्ध नहीं है';
        });
        return;
      }

      // Initialize camera controller
      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first,
            )
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first,
            );

      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      // Apply camera settings
      await _applyCameraSettings();

      setState(() {
        _isCameraInitialized = true;
        _errorMessage = null;
      });

      // Start document detection
      _detectionService.startDetection(_cameraController!,
          autoCapture: _isAutoCapture);
    } catch (e) {
      setState(() {
        _errorMessage = 'कैमरा प्रारंभ करने में त्रुटि';
        _isCameraInitialized = false;
      });
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<void> _applyCameraSettings() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized)
      return;

    try {
      await _cameraController!.setFocusMode(FocusMode.auto);
      if (!kIsWeb) {
        await _cameraController!
            .setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
      }
    } catch (e) {
      // Silently handle unsupported features
    }
  }

  void _listenToDetection() {
    _detectionService.detectionStream.listen((result) {
      if (!mounted) return;

      setState(() {
        _isDocumentDetected = result.isDetected;
        _detectedBounds = result.bounds;
      });

      if (result.shouldAutoCapture && _isAutoCapture) {
        _capturePhoto();
      }
    });
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _isCapturing) return;

    setState(() {
      _isCapturing = true;
    });

    try {
      HapticFeedback.heavyImpact();

      final XFile photo = await _cameraController!.takePicture();

      setState(() {
        _lastCapturedImage = photo.path;
        if (_isBatchMode) {
          _batchCount++;
        }
      });

      // Navigate to preview screen
      if (!_isBatchMode || _batchCount == 1) {
        _navigateToPreview(photo.path);
      }
    } catch (e) {
      _showErrorSnackBar('फोटो कैप्चर करने में त्रुटि');
    } finally {
      setState(() {
        _isCapturing = false;
      });
    }
  }

  void _navigateToPreview(String imagePath) {
    Navigator.pushNamed(
      context,
      '/document-preview-screen',
      arguments: {
        'imagePath': imagePath,
        'aspectRatio': _selectedAspectRatio,
        'isBatchMode': _isBatchMode,
        'batchCount': _batchCount,
      },
    );
  }

  Future<void> _openGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        _navigateToPreview(image.path);
      }
    } catch (e) {
      _showErrorSnackBar('गैलरी खोलने में त्रुटि');
    }
  }

  void _toggleFlash() {
    if (kIsWeb) return; // Flash not supported on web

    setState(() {
      _isFlashOn = !_isFlashOn;
    });
    _applyCameraSettings();
  }

  void _toggleAutoCapture() {
    setState(() {
      _isAutoCapture = !_isAutoCapture;
    });

    if (_cameraController != null) {
      _detectionService.stopDetection();
      _detectionService.startDetection(_cameraController!,
          autoCapture: _isAutoCapture);
    }
  }

  void _toggleBatchMode() {
    setState(() {
      _isBatchMode = !_isBatchMode;
      if (!_isBatchMode) {
        _batchCount = 0;
      }
    });
  }

  void _completeBatch() {
    if (_batchCount > 0) {
      Navigator.pushNamed(
        context,
        '/document-preview-screen',
        arguments: {
          'imagePath': _lastCapturedImage,
          'aspectRatio': _selectedAspectRatio,
          'isBatchMode': true,
          'batchCount': _batchCount,
          'isComplete': true,
        },
      );
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return _buildErrorView();
    }

    if (!_isCameraInitialized) {
      return _buildLoadingView();
    }

    return Stack(
      children: [
        _buildCameraPreview(),
        _buildOverlay(),
        _buildTopBar(),
        _buildBottomControls(),
        if (_showLowLightWarning) _buildLowLightWarning(),
      ],
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Container(
        margin: EdgeInsets.all(6.w),
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: 'error_outline',
              color: AppTheme.lightTheme.colorScheme.error,
              size: 48,
            ),
            SizedBox(height: 3.h),
            Text(
              _errorMessage!,
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('वापस जाएं'),
                ),
                ElevatedButton(
                  onPressed: _initializeCamera,
                  child: const Text('पुनः प्रयास करें'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
          SizedBox(height: 3.h),
          Text(
            'कैमरा प्रारंभ हो रहा है...',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    return SizedBox.expand(
      child: CameraPreview(_cameraController!),
    );
  }

  Widget _buildOverlay() {
    return CameraOverlayWidget(
      isDocumentDetected: _isDocumentDetected,
      detectedBounds: _detectedBounds,
      screenSize: MediaQuery.of(context).size,
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ScannerTopBarWidget(
        isFlashOn: _isFlashOn,
        selectedAspectRatio: _selectedAspectRatio,
        isAutoCapture: _isAutoCapture,
        onFlashToggle: _toggleFlash,
        onAspectRatioChanged: (ratio) {
          setState(() {
            _selectedAspectRatio = ratio;
          });
        },
        onAutoToggle: _toggleAutoCapture,
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: ScannerBottomControlsWidget(
        isDocumentDetected: _isDocumentDetected,
        isBatchMode: _isBatchMode,
        batchCount: _batchCount,
        lastCapturedImage: _lastCapturedImage,
        onCapture: _capturePhoto,
        onGalleryTap: _openGallery,
        onBatchToggle: _toggleBatchMode,
        onBatchComplete: _completeBatch,
      ),
    );
  }

  Widget _buildLowLightWarning() {
    return Positioned(
      top: 15.h,
      left: 4.w,
      right: 4.w,
      child: Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color:
              AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: 'warning',
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                'बेहतर परिणाम के लिए अधिक रोशनी की आवश्यकता',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _showLowLightWarning = false;
                });
              },
              child: CustomIconWidget(
                iconName: 'close',
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}