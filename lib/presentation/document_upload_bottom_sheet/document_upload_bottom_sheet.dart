import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/bottom_sheet_header.dart';
import './widgets/recent_uploads_section.dart';
import './widgets/upload_option_card.dart';

class DocumentUploadBottomSheet extends StatefulWidget {
  const DocumentUploadBottomSheet({Key? key}) : super(key: key);

  @override
  State<DocumentUploadBottomSheet> createState() =>
      _DocumentUploadBottomSheetState();
}

class _DocumentUploadBottomSheetState extends State<DocumentUploadBottomSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;

  // Mock recent documents data
  final List<Map<String, dynamic>> _recentDocuments = [
    {
      "id": "1",
      "name": "आधार कार्ड.pdf",
      "type": "pdf",
      "size": "2.3 MB",
      "thumbnail":
          "https://images.pexels.com/photos/6801648/pexels-photo-6801648.jpeg?auto=compress&cs=tinysrgb&w=400",
      "uploadDate": DateTime.now().subtract(const Duration(hours: 2)),
    },
    {
      "id": "2",
      "name": "पासपोर्ट.jpg",
      "type": "jpg",
      "size": "1.8 MB",
      "thumbnail":
          "https://images.pixabay.com/photo/2017/07/10/23/49/club-2492011_1280.jpg",
      "uploadDate": DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      "id": "3",
      "name": "बैंक स्टेटमेंट.pdf",
      "type": "pdf",
      "size": "4.1 MB",
      "thumbnail":
          "https://images.unsplash.com/photo-1554224155-6726b3ff858f?auto=format&fit=crop&w=400&q=80",
      "uploadDate": DateTime.now().subtract(const Duration(days: 3)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _closeBottomSheet() async {
    await _animationController.reverse();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;

    try {
      final status = await Permission.camera.request();
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }

  Future<bool> _requestStoragePermission() async {
    if (kIsWeb) return true;

    try {
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  void _showPermissionDialog(String permissionType) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'अनुमति आवश्यक',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          content: Text(
            permissionType == 'camera'
                ? 'दस्तावेज़ स्कैन करने के लिए कैमरा की अनुमति आवश्यक है।'
                : 'फ़ाइलों तक पहुंचने के लिए स्टोरेज की अनुमति आवश्यक है।',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'रद्द करें',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('सेटिंग्स खोलें'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleScanDocument() async {
    final hasPermission = await _requestCameraPermission();
    if (!hasPermission) {
      _showPermissionDialog('camera');
      return;
    }

    await _closeBottomSheet();
    if (mounted) {
      Navigator.pushNamed(context, '/document-scanner-screen');
    }
  }

  Future<void> _handleChooseFromPhotos() async {
    final hasPermission = await _requestStoragePermission();
    if (!hasPermission) {
      _showPermissionDialog('storage');
      return;
    }

    await _closeBottomSheet();
    // Navigate to photo picker or handle photo selection
    _showToast('फोटो चयन खोला जा रहा है...');
  }

  Future<void> _handleBrowseFiles() async {
    final hasPermission = await _requestStoragePermission();
    if (!hasPermission) {
      _showPermissionDialog('storage');
      return;
    }

    await _closeBottomSheet();
    // Navigate to file browser or handle file selection
    _showToast('फ़ाइल ब्राउज़र खोला जा रहा है...');
  }

  void _handleRecentDocumentTap(Map<String, dynamic> document) {
    _closeBottomSheet();
    Navigator.pushNamed(
      context,
      '/document-preview-screen',
      arguments: document,
    );
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.surface,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.onSurface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: EdgeInsets.all(4.w),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _closeBottomSheet();
        return false;
      },
      child: GestureDetector(
        onTap: _closeBottomSheet,
        child: Scaffold(
          backgroundColor: Colors.black.withValues(alpha: 0.5),
          body: GestureDetector(
            onTap: () {}, // Prevent tap from propagating to backdrop
            child: AnimatedBuilder(
              animation: _slideAnimation,
              builder: (context, child) {
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Transform.translate(
                    offset: Offset(0, _slideAnimation.value * 100.h),
                    child: Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        maxHeight: 85.h,
                        minHeight: 50.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surface,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.lightTheme.colorScheme.shadow
                                .withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Header with drag handle and title
                              BottomSheetHeader(
                                onClose: _closeBottomSheet,
                              ),

                              SizedBox(height: 2.h),

                              // Upload options
                              UploadOptionCard(
                                iconName: 'document_scanner',
                                title: 'दस्तावेज़ स्कैन करें',
                                description:
                                    'AI-पावर्ड एज डिटेक्शन और ऑटो-क्रॉप के साथ कैमरा खोलें',
                                supportedFormats:
                                    'स्वचालित किनारा पहचान • उच्च गुणवत्ता स्कैन',
                                onTap: _handleScanDocument,
                                isHighlighted: true,
                              ),

                              UploadOptionCard(
                                iconName: 'photo_library',
                                title: 'फोटो से चुनें',
                                description:
                                    'मल्टी-सेलेक्ट के साथ फोटो गैलरी से चुनें',
                                supportedFormats:
                                    'JPG, PNG, HEIC • अधिकतम 50MB',
                                onTap: _handleChooseFromPhotos,
                              ),

                              UploadOptionCard(
                                iconName: 'folder_open',
                                title: 'फ़ाइलें ब्राउज़ करें',
                                description:
                                    'PDF, दस्तावेज़ और अन्य फ़ाइलों के लिए फ़ाइल ब्राउज़र खोलें',
                                supportedFormats:
                                    'PDF, DOC, DOCX, Images • अधिकतम 50MB',
                                onTap: _handleBrowseFiles,
                              ),

                              SizedBox(height: 2.h),

                              // Recent uploads section
                              RecentUploadsSection(
                                recentDocuments: _recentDocuments,
                                onDocumentTap: _handleRecentDocumentTap,
                              ),

                              SizedBox(height: 4.h),

                              // File size limit info
                              Container(
                                margin: EdgeInsets.symmetric(horizontal: 4.w),
                                padding: EdgeInsets.all(3.w),
                                decoration: BoxDecoration(
                                  color: AppTheme.lightTheme.colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    CustomIconWidget(
                                      iconName: 'info_outline',
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                      size: 4.w,
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Text(
                                        'अधिकतम फ़ाइल साइज़: 50MB • समर्थित प्रारूप: PDF, DOC, DOCX, JPG, PNG',
                                        style: AppTheme
                                            .lightTheme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: AppTheme.lightTheme.colorScheme
                                              .onSurfaceVariant,
                                          fontSize: 10.sp,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 2.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
