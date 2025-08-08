import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PatternInputWidget extends StatefulWidget {
  final List<int> pattern;
  final Function(List<int>) onPatternChanged;
  final bool isConfirmMode;
  final String? errorMessage;

  const PatternInputWidget({
    Key? key,
    required this.pattern,
    required this.onPatternChanged,
    this.isConfirmMode = false,
    this.errorMessage,
  }) : super(key: key);

  @override
  State<PatternInputWidget> createState() => _PatternInputWidgetState();
}

class _PatternInputWidgetState extends State<PatternInputWidget> {
  bool _isDrawing = false;
  List<Offset> _linePoints = [];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Pattern Grid
        Container(
          width: 80.w,
          height: 80.w,
          child: GestureDetector(
            onPanStart: (details) {
              _isDrawing = true;
              _linePoints.clear();
              _handlePanUpdate(details.localPosition);
            },
            onPanUpdate: (details) {
              if (_isDrawing) {
                _handlePanUpdate(details.localPosition);
              }
            },
            onPanEnd: (details) {
              _isDrawing = false;
              _linePoints.clear();
              setState(() {});
            },
            child: CustomPaint(
              painter: PatternPainter(
                selectedDots: widget.pattern,
                linePoints: _linePoints,
                isDrawing: _isDrawing,
              ),
              child: Container(
                width: 80.w,
                height: 80.w,
                child: _buildPatternGrid(),
              ),
            ),
          ),
        ),

        SizedBox(height: 2.h),

        // Pattern Instructions
        Container(
          width: 80.w,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: 'info_outline',
                color: AppTheme.lightTheme.primaryColor,
                size: 20,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  widget.isConfirmMode
                      ? 'कृपया अपना पैटर्न दोबारा बनाएं'
                      : 'कम से कम 4 डॉट्स को जोड़कर पैटर्न बनाएं',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Error Message
        if (widget.errorMessage != null) ...[
          SizedBox(height: 2.h),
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
                    widget.errorMessage!,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        SizedBox(height: 2.h),

        // Clear Pattern Button
        if (widget.pattern.isNotEmpty)
          TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              widget.onPatternChanged([]);
            },
            child: Text(
              'पैटर्न साफ़ करें',
              style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                color: AppTheme.lightTheme.primaryColor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPatternGrid() {
    return GridView.builder(
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8.w,
        crossAxisSpacing: 8.w,
      ),
      itemCount: 9,
      itemBuilder: (context, index) {
        bool isSelected = widget.pattern.contains(index);
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: isSelected
              ? Center(
                  child: Container(
                    width: 4.w,
                    height: 4.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  void _handlePanUpdate(Offset position) {
    // Calculate which dot is being touched
    double dotSize = (80.w - 16.w) / 3; // Grid size minus spacing divided by 3
    double spacing = 8.w;

    for (int i = 0; i < 9; i++) {
      int row = i ~/ 3;
      int col = i % 3;

      double dotCenterX = (col * (dotSize + spacing)) + (dotSize / 2);
      double dotCenterY = (row * (dotSize + spacing)) + (dotSize / 2);

      double distance = (position - Offset(dotCenterX, dotCenterY)).distance;

      if (distance <= dotSize / 2 && !widget.pattern.contains(i)) {
        HapticFeedback.lightImpact();
        List<int> newPattern = List.from(widget.pattern);
        newPattern.add(i);
        widget.onPatternChanged(newPattern);
        break;
      }
    }

    _linePoints.add(position);
    setState(() {});
  }
}

class PatternPainter extends CustomPainter {
  final List<int> selectedDots;
  final List<Offset> linePoints;
  final bool isDrawing;

  PatternPainter({
    required this.selectedDots,
    required this.linePoints,
    required this.isDrawing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedDots.length < 2 && !isDrawing) return;

    Paint linePaint = Paint()
      ..color = AppTheme.lightTheme.primaryColor.withValues(alpha: 0.6)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // Draw lines between selected dots
    for (int i = 0; i < selectedDots.length - 1; i++) {
      Offset start = _getDotCenter(selectedDots[i], size);
      Offset end = _getDotCenter(selectedDots[i + 1], size);
      canvas.drawLine(start, end, linePaint);
    }

    // Draw current drawing line
    if (isDrawing && linePoints.isNotEmpty && selectedDots.isNotEmpty) {
      Offset lastDot = _getDotCenter(selectedDots.last, size);
      Offset currentPoint = linePoints.last;
      canvas.drawLine(lastDot, currentPoint, linePaint);
    }
  }

  Offset _getDotCenter(int index, Size size) {
    int row = index ~/ 3;
    int col = index % 3;

    double dotSize = (size.width - 16.w) / 3;
    double spacing = 8.w;

    double centerX = (col * (dotSize + spacing)) + (dotSize / 2);
    double centerY = (row * (dotSize + spacing)) + (dotSize / 2);

    return Offset(centerX, centerY);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
