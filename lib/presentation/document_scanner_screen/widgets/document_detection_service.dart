import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class DocumentDetectionService {
  static const Duration _detectionInterval = Duration(milliseconds: 100);
  static const Duration _autoCaptureDuration = Duration(seconds: 2);

  Timer? _detectionTimer;
  Timer? _autoCaptureTimer;
  bool _isDetecting = false;
  Rect? _lastDetectedBounds;
  int _stableDetectionCount = 0;

  final StreamController<DocumentDetectionResult> _detectionController =
      StreamController<DocumentDetectionResult>.broadcast();

  Stream<DocumentDetectionResult> get detectionStream =>
      _detectionController.stream;

  void startDetection(CameraController cameraController,
      {bool autoCapture = false}) {
    if (_isDetecting) return;

    _isDetecting = true;
    _detectionTimer = Timer.periodic(_detectionInterval, (timer) {
      _performDetection(cameraController, autoCapture);
    });
  }

  void stopDetection() {
    _isDetecting = false;
    _detectionTimer?.cancel();
    _autoCaptureTimer?.cancel();
    _stableDetectionCount = 0;
    _lastDetectedBounds = null;
  }

  void _performDetection(CameraController cameraController, bool autoCapture) {
    if (!cameraController.value.isInitialized) return;

    // Simulate document detection using camera preview size
    final size = cameraController.value.previewSize;
    if (size == null) return;

    // Mock document detection - in real implementation, this would use
    // ML Kit Document Scanner or Vision framework
    final detectionResult = _simulateDocumentDetection(size);

    if (detectionResult.isDetected && autoCapture) {
      _handleAutoCapture(detectionResult);
    }

    _detectionController.add(detectionResult);
  }

  DocumentDetectionResult _simulateDocumentDetection(Size previewSize) {
    // Simulate document detection with random variations
    final random = Random();
    final isDetected = random.nextDouble() > 0.3; // 70% detection rate

    if (!isDetected) {
      _stableDetectionCount = 0;
      _lastDetectedBounds = null;
      return DocumentDetectionResult(
        isDetected: false,
        bounds: null,
        confidence: 0.0,
      );
    }

    // Generate realistic document bounds
    final centerX = previewSize.width * (0.4 + random.nextDouble() * 0.2);
    final centerY = previewSize.height * (0.4 + random.nextDouble() * 0.2);
    final width = previewSize.width * (0.6 + random.nextDouble() * 0.2);
    final height = previewSize.height * (0.4 + random.nextDouble() * 0.2);

    final bounds = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: width,
      height: height,
    );

    // Check if detection is stable
    final isStable = _isDetectionStable(bounds);
    if (isStable) {
      _stableDetectionCount++;
    } else {
      _stableDetectionCount = 0;
    }

    _lastDetectedBounds = bounds;

    return DocumentDetectionResult(
      isDetected: true,
      bounds: bounds,
      confidence: 0.8 + random.nextDouble() * 0.2,
      isStable: _stableDetectionCount >= 10, // Stable for 1 second
    );
  }

  bool _isDetectionStable(Rect currentBounds) {
    if (_lastDetectedBounds == null) return false;

    final centerDiff =
        (currentBounds.center - _lastDetectedBounds!.center).distance;
    final sizeDiff =
        (currentBounds.size.width - _lastDetectedBounds!.size.width).abs() +
            (currentBounds.size.height - _lastDetectedBounds!.size.height)
                .abs();

    return centerDiff < 20 && sizeDiff < 30;
  }

  void _handleAutoCapture(DocumentDetectionResult result) {
    if (!result.isStable) {
      _autoCaptureTimer?.cancel();
      return;
    }

    _autoCaptureTimer ??= Timer(_autoCaptureDuration, () {
      _detectionController.add(result.copyWith(shouldAutoCapture: true));
      _autoCaptureTimer = null;
    });
  }

  void dispose() {
    stopDetection();
    _detectionController.close();
  }
}

class DocumentDetectionResult {
  final bool isDetected;
  final Rect? bounds;
  final double confidence;
  final bool isStable;
  final bool shouldAutoCapture;

  const DocumentDetectionResult({
    required this.isDetected,
    this.bounds,
    required this.confidence,
    this.isStable = false,
    this.shouldAutoCapture = false,
  });

  DocumentDetectionResult copyWith({
    bool? isDetected,
    Rect? bounds,
    double? confidence,
    bool? isStable,
    bool? shouldAutoCapture,
  }) {
    return DocumentDetectionResult(
      isDetected: isDetected ?? this.isDetected,
      bounds: bounds ?? this.bounds,
      confidence: confidence ?? this.confidence,
      isStable: isStable ?? this.isStable,
      shouldAutoCapture: shouldAutoCapture ?? this.shouldAutoCapture,
    );
  }
}
