import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DocumentHeaderWidget extends StatefulWidget {
  final String documentName;
  final VoidCallback onSharePressed;
  final VoidCallback onMorePressed;
  final Function(String) onNameChanged;

  const DocumentHeaderWidget({
    Key? key,
    required this.documentName,
    required this.onSharePressed,
    required this.onMorePressed,
    required this.onNameChanged,
  }) : super(key: key);

  @override
  State<DocumentHeaderWidget> createState() => _DocumentHeaderWidgetState();
}

class _DocumentHeaderWidgetState extends State<DocumentHeaderWidget> {
  bool _isEditing = false;
  late TextEditingController _nameController;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.documentName);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() {
      _isEditing = true;
    });
    _focusNode.requestFocus();
  }

  void _finishEditing() {
    setState(() {
      _isEditing = false;
    });
    widget.onNameChanged(_nameController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12.h,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: EdgeInsets.all(2.w),
                child: CustomIconWidget(
                  iconName: 'arrow_back',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 6.w,
                ),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: _isEditing
                  ? TextField(
                      controller: _nameController,
                      focusNode: _focusNode,
                      style: AppTheme.lightTheme.textTheme.titleMedium,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 1.h),
                      ),
                      onSubmitted: (_) => _finishEditing(),
                      onTapOutside: (_) => _finishEditing(),
                    )
                  : GestureDetector(
                      onTap: _startEditing,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 1.h),
                        child: Text(
                          widget.documentName,
                          style: AppTheme.lightTheme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
            ),
            SizedBox(width: 3.w),
            GestureDetector(
              onTap: widget.onSharePressed,
              child: Container(
                padding: EdgeInsets.all(2.w),
                child: CustomIconWidget(
                  iconName: 'share',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 6.w,
                ),
              ),
            ),
            SizedBox(width: 2.w),
            GestureDetector(
              onTap: widget.onMorePressed,
              child: Container(
                padding: EdgeInsets.all(2.w),
                child: CustomIconWidget(
                  iconName: 'more_vert',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 6.w,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
