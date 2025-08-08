import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PinInputWidget extends StatelessWidget {
  final String pin;
  final Function(String) onPinChanged;
  final bool isConfirmMode;
  final String? errorMessage;

  const PinInputWidget({
    Key? key,
    required this.pin,
    required this.onPinChanged,
    this.isConfirmMode = false,
    this.errorMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // PIN Display
        Container(
          width: 80.w,
          padding: EdgeInsets.symmetric(vertical: 3.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(6, (index) {
              return Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < pin.length
                      ? AppTheme.lightTheme.primaryColor
                      : AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                child: index < pin.length
                    ? Center(
                        child: Container(
                          width: 3.w,
                          height: 3.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : null,
              );
            }),
          ),
        ),

        // Error Message
        if (errorMessage != null) ...[
          SizedBox(height: 1.h),
          Container(
            width: 80.w,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'error_outline',
                  color: AppTheme.lightTheme.colorScheme.error,
                  size: 16,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        SizedBox(height: 4.h),

        // Numeric Keypad
        Container(
          width: 80.w,
          child: Column(
            children: [
              // First Row (1, 2, 3)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildKeypadButton(context, '1'),
                  _buildKeypadButton(context, '2'),
                  _buildKeypadButton(context, '3'),
                ],
              ),
              SizedBox(height: 2.h),

              // Second Row (4, 5, 6)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildKeypadButton(context, '4'),
                  _buildKeypadButton(context, '5'),
                  _buildKeypadButton(context, '6'),
                ],
              ),
              SizedBox(height: 2.h),

              // Third Row (7, 8, 9)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildKeypadButton(context, '7'),
                  _buildKeypadButton(context, '8'),
                  _buildKeypadButton(context, '9'),
                ],
              ),
              SizedBox(height: 2.h),

              // Fourth Row (empty, 0, backspace)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(width: 18.w, height: 18.w), // Empty space
                  _buildKeypadButton(context, '0'),
                  _buildBackspaceButton(context),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKeypadButton(BuildContext context, String number) {
    return GestureDetector(
      onTap: () {
        if (pin.length < 6) {
          HapticFeedback.lightImpact();
          onPinChanged(pin + number);
        }
      },
      child: Container(
        width: 18.w,
        height: 18.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            number,
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (pin.isNotEmpty) {
          HapticFeedback.lightImpact();
          onPinChanged(pin.substring(0, pin.length - 1));
        }
      },
      child: Container(
        width: 18.w,
        height: 18.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pin.isNotEmpty
              ? AppTheme.lightTheme.colorScheme.surfaceContainerHighest
              : Colors.transparent,
          border: pin.isNotEmpty
              ? Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                  width: 1,
                )
              : null,
        ),
        child: pin.isNotEmpty
            ? Center(
                child: CustomIconWidget(
                  iconName: 'backspace',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 24,
                ),
              )
            : null,
      ),
    );
  }
}
