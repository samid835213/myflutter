import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DocumentToolbarWidget extends StatelessWidget {
  final bool isLocked;
  final bool isImage;
  final VoidCallback onEditPressed;
  final VoidCallback onRotatePressed;
  final VoidCallback onDownloadPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback onLockTogglePressed;

  const DocumentToolbarWidget({
    Key? key,
    required this.isLocked,
    required this.isImage,
    required this.onEditPressed,
    required this.onRotatePressed,
    required this.onDownloadPressed,
    required this.onDeletePressed,
    required this.onLockTogglePressed,
  }) : super(key: key);

  Widget _buildToolbarButton({
    required String iconName,
    required String label,
    required VoidCallback onPressed,
    Color? iconColor,
    bool isEnabled = true,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: isEnabled ? onPressed : null,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomIconWidget(
                iconName: iconName,
                color: isEnabled
                    ? (iconColor ?? AppTheme.lightTheme.colorScheme.onSurface)
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.5),
                size: 6.w,
              ),
              SizedBox(height: 0.5.h),
              Text(
                label,
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: isEnabled
                      ? AppTheme.lightTheme.colorScheme.onSurface
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.5),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _buildToolbarButton(
              iconName: 'edit',
              label: 'Edit',
              onPressed: onEditPressed,
              isEnabled: isImage && !isLocked,
            ),
            _buildToolbarButton(
              iconName: 'rotate_right',
              label: 'Rotate',
              onPressed: onRotatePressed,
              isEnabled: !isLocked,
            ),
            _buildToolbarButton(
              iconName: 'download',
              label: 'Download',
              onPressed: onDownloadPressed,
            ),
            _buildToolbarButton(
              iconName: 'delete',
              label: 'Delete',
              onPressed: onDeletePressed,
              iconColor: AppTheme.lightTheme.colorScheme.error,
              isEnabled: !isLocked,
            ),
            _buildToolbarButton(
              iconName: isLocked ? 'lock' : 'lock_open',
              label: isLocked ? 'Unlock' : 'Lock',
              onPressed: onLockTogglePressed,
              iconColor: isLocked
                  ? AppTheme.lightTheme.colorScheme.error
                  : AppTheme.lightTheme.colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
