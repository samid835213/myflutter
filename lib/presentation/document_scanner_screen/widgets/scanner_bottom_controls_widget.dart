import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../widgets/custom_image_widget.dart';

class ScannerBottomControlsWidget extends StatelessWidget {
  final bool isDocumentDetected;
  final bool isBatchMode;
  final int batchCount;
  final String? lastCapturedImage;
  final VoidCallback onCapture;
  final VoidCallback onGalleryTap;
  final VoidCallback onBatchToggle;
  final VoidCallback? onBatchComplete;

  const ScannerBottomControlsWidget({
    super.key,
    required this.isDocumentDetected,
    required this.isBatchMode,
    required this.batchCount,
    this.lastCapturedImage,
    required this.onCapture,
    required this.onGalleryTap,
    required this.onBatchToggle,
    this.onBatchComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withValues(alpha: 0.8),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isBatchMode) _buildBatchIndicator(),
            SizedBox(height: 2.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildGalleryButton(),
                _buildCaptureButton(),
                _buildBatchButton(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatchIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: 'collections',
            color: Colors.white,
            size: 20,
          ),
          SizedBox(width: 2.w),
          Text(
            'बैच मोड: $batchCount पेज',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (batchCount > 0) ...[
            SizedBox(width: 3.w),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onBatchComplete?.call();
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'पूर्ण',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGalleryButton() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onGalleryTap();
      },
      child: Container(
        width: 15.w,
        height: 15.w,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: lastCapturedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: CustomImageWidget(
                  imageUrl: lastCapturedImage!,
                  width: 15.w,
                  height: 15.w,
                  fit: BoxFit.cover,
                ),
              )
            : CustomIconWidget(
                iconName: 'photo_library',
                color: Colors.white,
                size: 24,
              ),
      ),
    );
  }

  Widget _buildCaptureButton() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.heavyImpact();
        onCapture();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 20.w,
        height: 20.w,
        decoration: BoxDecoration(
          color: isDocumentDetected
              ? AppTheme.lightTheme.colorScheme.secondary
              : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDocumentDetected
                ? AppTheme.lightTheme.colorScheme.secondary
                : AppTheme.lightTheme.colorScheme.primary,
            width: 4,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AnimatedScale(
          scale: isDocumentDetected ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: CustomIconWidget(
            iconName: 'camera_alt',
            color: isDocumentDetected
                ? Colors.white
                : AppTheme.lightTheme.colorScheme.primary,
            size: 32,
          ),
        ),
      ),
    );
  }

  Widget _buildBatchButton() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onBatchToggle();
      },
      child: Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isBatchMode
              ? AppTheme.lightTheme.colorScheme.primary
              : Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: 'collections',
              color: Colors.white,
              size: 24,
            ),
            SizedBox(height: 0.5.h),
            Text(
              'बैच',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}