import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MoreOptionsBottomSheet extends StatelessWidget {
  final bool isLocked;
  final VoidCallback onRenamePressed;
  final VoidCallback onDuplicatePressed;
  final VoidCallback onMovePressed;
  final VoidCallback onPropertiesPressed;
  final VoidCallback onVersionHistoryPressed;

  const MoreOptionsBottomSheet({
    Key? key,
    required this.isLocked,
    required this.onRenamePressed,
    required this.onDuplicatePressed,
    required this.onMovePressed,
    required this.onPropertiesPressed,
    required this.onVersionHistoryPressed,
  }) : super(key: key);

  Widget _buildOptionItem({
    required String iconName,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    bool isEnabled = true,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: isEnabled
                    ? (iconColor ?? AppTheme.lightTheme.colorScheme.primary)
                        .withValues(alpha: 0.1)
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: iconName,
                color: isEnabled
                    ? (iconColor ?? AppTheme.lightTheme.colorScheme.primary)
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.5),
                size: 5.w,
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      color: isEnabled
                          ? AppTheme.lightTheme.colorScheme.onSurface
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: isEnabled
                          ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            if (!isEnabled)
              CustomIconWidget(
                iconName: 'lock',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.5),
                size: 4.w,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'more_horiz',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Text(
                'More Options',
                style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildOptionItem(
            iconName: 'edit',
            title: 'Rename',
            subtitle: 'Change document name',
            onTap: () {
              Navigator.pop(context);
              onRenamePressed();
            },
            isEnabled: !isLocked,
          ),
          _buildOptionItem(
            iconName: 'content_copy',
            title: 'Duplicate',
            subtitle: 'Create a copy of this document',
            onTap: () {
              Navigator.pop(context);
              onDuplicatePressed();
            },
          ),
          _buildOptionItem(
            iconName: 'folder',
            title: 'Move to Folder',
            subtitle: 'Organize in a different folder',
            onTap: () {
              Navigator.pop(context);
              onMovePressed();
            },
            isEnabled: !isLocked,
          ),
          _buildOptionItem(
            iconName: 'history',
            title: 'Version History',
            subtitle: 'View previous versions',
            onTap: () {
              Navigator.pop(context);
              onVersionHistoryPressed();
            },
          ),
          _buildOptionItem(
            iconName: 'info',
            title: 'Properties',
            subtitle: 'View document details and metadata',
            onTap: () {
              Navigator.pop(context);
              onPropertiesPressed();
            },
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }
}
