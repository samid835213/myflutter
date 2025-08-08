import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/document_header_widget.dart';
import './widgets/document_toolbar_widget.dart';
import './widgets/document_viewer_widget.dart';
import './widgets/more_options_bottom_sheet.dart';
import './widgets/share_options_bottom_sheet.dart';

class DocumentPreviewScreen extends StatefulWidget {
  const DocumentPreviewScreen({Key? key}) : super(key: key);

  @override
  State<DocumentPreviewScreen> createState() => _DocumentPreviewScreenState();
}

class _DocumentPreviewScreenState extends State<DocumentPreviewScreen> {
  // Mock document data
  final Map<String, dynamic> _documentData = {
    "id": "doc_001",
    "name": "Passport_Copy.pdf",
    "type": "pdf",
    "url":
        "https://images.unsplash.com/photo-1554224155-6726b3ff858f?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    "isLocked": false,
    "isEncrypted": true,
    "size": "2.4 MB",
    "uploadDate": "2025-08-05",
    "lastModified": "2025-08-07",
    "pages": 3,
    "owner": "user@securevault.com",
    "category": "Identity Documents",
    "tags": ["passport", "travel", "identity"],
    "watermark": "SecureVault - user@securevault.com"
  };

  int _currentPage = 0;
  bool _isLoading = false;
  String _documentName = "";
  bool _isLocked = false;
  String _documentType = "";
  String _documentUrl = "";
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _initializeDocument();
  }

  void _initializeDocument() {
    setState(() {
      _documentName = (_documentData["name"] as String?) ?? "Unknown Document";
      _isLocked = (_documentData["isLocked"] as bool?) ?? false;
      _documentType = (_documentData["type"] as String?) ?? "unknown";
      _documentUrl = (_documentData["url"] as String?) ?? "";
      _totalPages = (_documentData["pages"] as int?) ?? 1;
    });
  }

  void _handleNameChanged(String newName) {
    if (newName.trim().isNotEmpty && newName != _documentName) {
      setState(() {
        _documentName = newName.trim();
      });
      _showSuccessMessage("Document renamed successfully");
    }
  }

  void _handleSharePressed() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ShareOptionsBottomSheet(
        onShareOptionSelected: _createShareLink,
      ),
    );
  }

  void _createShareLink(String expiration) {
    setState(() {
      _isLoading = true;
    });

    // Simulate link creation
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        final String mockLink =
            "https://securevault.app/share/doc_001_${DateTime.now().millisecondsSinceEpoch}";

        // Copy to clipboard
        Clipboard.setData(ClipboardData(text: mockLink));

        _showSuccessMessage("Secure link created and copied to clipboard");
      }
    });
  }

  void _handleMorePressed() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MoreOptionsBottomSheet(
        isLocked: _isLocked,
        onRenamePressed: _handleRename,
        onDuplicatePressed: _handleDuplicate,
        onMovePressed: _handleMove,
        onPropertiesPressed: _handleProperties,
        onVersionHistoryPressed: _handleVersionHistory,
      ),
    );
  }

  void _handleRename() {
    // This would typically open a rename dialog
    _showInfoMessage("Rename functionality would open here");
  }

  void _handleDuplicate() {
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showSuccessMessage("Document duplicated successfully");
      }
    });
  }

  void _handleMove() {
    _showInfoMessage("Move to folder functionality would open here");
  }

  void _handleProperties() {
    _showDocumentProperties();
  }

  void _handleVersionHistory() {
    _showInfoMessage("Version history would display here");
  }

  void _showDocumentProperties() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Document Properties',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPropertyRow('Name', _documentName),
              _buildPropertyRow('Type', _documentType.toUpperCase()),
              _buildPropertyRow(
                  'Size', (_documentData["size"] as String?) ?? "Unknown"),
              _buildPropertyRow('Pages', _totalPages.toString()),
              _buildPropertyRow('Created',
                  (_documentData["uploadDate"] as String?) ?? "Unknown"),
              _buildPropertyRow('Modified',
                  (_documentData["lastModified"] as String?) ?? "Unknown"),
              _buildPropertyRow('Category',
                  (_documentData["category"] as String?) ?? "Uncategorized"),
              _buildPropertyRow('Encrypted',
                  _documentData["isEncrypted"] == true ? "Yes" : "No"),
              _buildPropertyRow('Status', _isLocked ? "Locked" : "Unlocked"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20.w,
            child: Text(
              '$label:',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  void _handlePageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _handleEditPressed() {
    if (_documentType.toLowerCase().contains('image') ||
        _documentType.toLowerCase().contains('jpg') ||
        _documentType.toLowerCase().contains('png')) {
      _showInfoMessage("Image editor would open here");
    } else {
      _showInfoMessage("Edit not available for this document type");
    }
  }

  void _handleRotatePressed() {
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showSuccessMessage("Document rotated successfully");
      }
    });
  }

  void _handleDownloadPressed() {
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showSuccessMessage("Document downloaded to device");
      }
    });
  }

  void _handleDeletePressed() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Document',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          'Are you sure you want to delete "$_documentName"? This action cannot be undone.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmDelete();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete() {
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.pop(context);
        // Would typically navigate back to dashboard
      }
    });
  }

  void _handleLockTogglePressed() {
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _isLocked = !_isLocked;
          _isLoading = false;
        });
        _showSuccessMessage(
            _isLocked ? "Document locked" : "Document unlocked");
      }
    });
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: Colors.white,
              size: 5.w,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                message,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showInfoMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'info',
              color: Colors.white,
              size: 5.w,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                message,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      body: Stack(
        children: [
          Column(
            children: [
              DocumentHeaderWidget(
                documentName: _documentName,
                onSharePressed: _handleSharePressed,
                onMorePressed: _handleMorePressed,
                onNameChanged: _handleNameChanged,
              ),
              Expanded(
                child: DocumentViewerWidget(
                  documentUrl: _documentUrl,
                  documentType: _documentType,
                  currentPage: _currentPage,
                  totalPages: _totalPages,
                  onPageChanged: _handlePageChanged,
                ),
              ),
              DocumentToolbarWidget(
                isLocked: _isLocked,
                isImage: _documentType.toLowerCase().contains('image') ||
                    _documentType.toLowerCase().contains('jpg') ||
                    _documentType.toLowerCase().contains('png'),
                onEditPressed: _handleEditPressed,
                onRotatePressed: _handleRotatePressed,
                onDownloadPressed: _handleDownloadPressed,
                onDeletePressed: _handleDeletePressed,
                onLockTogglePressed: _handleLockTogglePressed,
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 8.w,
                        height: 8.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.lightTheme.colorScheme.primary,
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Processing...',
                        style: AppTheme.lightTheme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
