import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';

class ScannerTopBarWidget extends StatelessWidget {
  final bool isFlashOn;
  final String selectedAspectRatio;
  final bool isAutoCapture;
  final VoidCallback onFlashToggle;
  final ValueChanged<String> onAspectRatioChanged;
  final VoidCallback onAutoToggle;
  final VoidCallback onClose;

  const ScannerTopBarWidget({
    super.key,
    required this.isFlashOn,
    required this.selectedAspectRatio,
    required this.isAutoCapture,
    required this.onFlashToggle,
    required this.onAspectRatioChanged,
    required this.onAutoToggle,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLeftControls(),
            _buildCenterControls(),
            _buildRightControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftControls() {
    return Row(
      children: [
        _buildControlButton(
          icon: isFlashOn ? 'flash_on' : 'flash_off',
          onTap: onFlashToggle,
          isActive: isFlashOn,
        ),
        SizedBox(width: 3.w),
        _buildControlButton(
          icon: 'auto_mode',
          onTap: onAutoToggle,
          isActive: isAutoCapture,
        ),
      ],
    );
  }

  Widget _buildCenterControls() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<String>(
        value: selectedAspectRatio,
        dropdownColor: Colors.black87,
        underline: const SizedBox(),
        icon: CustomIconWidget(
          iconName: 'keyboard_arrow_down',
          color: Colors.white,
          size: 20,
        ),
        style: TextStyle(
          color: Colors.white,
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
        ),
        items: const [
          DropdownMenuItem(value: 'auto', child: Text('ऑटो')),
          DropdownMenuItem(value: 'a4', child: Text('A4')),
          DropdownMenuItem(
              value: 'business_card', child: Text('बिज़नेस कार्ड')),
        ],
        onChanged: (value) {
          if (value != null) {
            HapticFeedback.selectionClick();
            onAspectRatioChanged(value);
          }
        },
      ),
    );
  }

  Widget _buildRightControls() {
    return _buildControlButton(
      icon: 'close',
      onTap: onClose,
      isActive: false,
    );
  }

  Widget _buildControlButton({
    required String icon,
    required VoidCallback onTap,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8)
              : Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomIconWidget(
          iconName: icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}