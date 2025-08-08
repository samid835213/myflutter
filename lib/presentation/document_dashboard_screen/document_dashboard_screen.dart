import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_export.dart';
import './widgets/category_filter_chip_widget.dart';
import './widgets/dashboard_header_widget.dart';
import './widgets/document_card_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/search_bar_widget.dart';

class DocumentDashboardScreen extends StatefulWidget {
  const DocumentDashboardScreen({Key? key}) : super(key: key);

  @override
  State<DocumentDashboardScreen> createState() =>
      _DocumentDashboardScreenState();
}

class _DocumentDashboardScreenState extends State<DocumentDashboardScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;

  bool _isSearchCollapsed = false;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isRefreshing = false;

  // User data from Firebase Auth
  User? _currentUser;
  Map<String, dynamic> _userData = {};

  // Documents data - initially empty
  final List<Map<String, dynamic>> _allDocuments = [];

  List<Map<String, dynamic>> _filteredDocuments = [];
  List<String> _categories = [
    'All',
    'Identity',
    'Insurance',
    'Financial',
    'Legal',
    'Medical'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController = ScrollController();
    _filteredDocuments = List.from(_allDocuments);
    
    // Initialize user data from Firebase Auth
    _initializeUserData();

    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && !_isSearchCollapsed) {
        setState(() => _isSearchCollapsed = true);
      } else if (_scrollController.offset <= 100 && _isSearchCollapsed) {
        setState(() => _isSearchCollapsed = false);
      }
    });
  }

  void _initializeUserData() {
    _currentUser = FirebaseAuth.instance.currentUser;
    if (_currentUser != null) {
      setState(() {
        _userData = {
          'name': _currentUser!.displayName ?? 'User',
          'email': _currentUser!.email ?? '',
          'avatarUrl': _currentUser!.photoURL,
        };
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _filterDocuments() {
    setState(() {
      _filteredDocuments = _allDocuments.where((doc) {
        final matchesSearch = _searchQuery.isEmpty ||
            (doc['name'] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (doc['category'] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());

        final matchesCategory =
            _selectedCategory == 'All' || doc['category'] == _selectedCategory;

        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  Future<void> _refreshDocuments() async {
    setState(() => _isRefreshing = true);

    // Simulate network call
    await Future.delayed(Duration(seconds: 2));

    // Add haptic feedback
    HapticFeedback.lightImpact();

    setState(() => _isRefreshing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Documents synced successfully'),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      ),
    );
  }

  void _showDocumentContextMenu(Map<String, dynamic> document) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10.w,
              height: 1.h,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  Text(
                    document['name'],
                    style: AppTheme.lightTheme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 3.h),
                  _buildContextMenuItem('edit', 'Rename', () {
                    Navigator.pop(context);
                    _showRenameDialog(document);
                  }),
                  _buildContextMenuItem(
                    document['isLocked'] ? 'lock_open' : 'lock',
                    document['isLocked'] ? 'Unlock' : 'Lock',
                    () {
                      Navigator.pop(context);
                      _toggleDocumentLock(document);
                    },
                  ),
                  _buildContextMenuItem('share', 'Share', () {
                    Navigator.pop(context);
                    _shareDocument(document);
                  }),
                  _buildContextMenuItem('folder', 'Move to Folder', () {
                    Navigator.pop(context);
                    _showMoveToFolderDialog(document);
                  }),
                  _buildContextMenuItem('delete', 'Delete', () {
                    Navigator.pop(context);
                    _deleteDocument(document);
                  }, isDestructive: true),
                  SizedBox(height: 2.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContextMenuItem(
      String iconName, String title, VoidCallback onTap,
      {bool isDestructive = false}) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: iconName,
        color: isDestructive
            ? AppTheme.lightTheme.colorScheme.error
            : AppTheme.lightTheme.colorScheme.onSurface,
        size: 6.w,
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
          color: isDestructive
              ? AppTheme.lightTheme.colorScheme.error
              : AppTheme.lightTheme.colorScheme.onSurface,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showRenameDialog(Map<String, dynamic> document) {
    final TextEditingController controller =
        TextEditingController(text: document['name']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rename Document'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Document Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                document['name'] = controller.text;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Document renamed successfully')),
              );
            },
            child: Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _toggleDocumentLock(Map<String, dynamic> document) {
    setState(() {
      document['isLocked'] = !document['isLocked'];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            document['isLocked'] ? 'Document locked' : 'Document unlocked'),
      ),
    );
  }

  void _shareDocument(Map<String, dynamic> document) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing ${document['name']}')),
    );
  }

  void _showMoveToFolderDialog(Map<String, dynamic> document) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Move to Folder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _categories.where((cat) => cat != 'All').map((folder) {
            return ListTile(
              leading: CustomIconWidget(
                iconName: 'folder',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              title: Text(folder),
              onTap: () {
                setState(() {
                  document['category'] = folder;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Document moved to $folder')),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _deleteDocument(Map<String, dynamic> document) {
    setState(() {
      _allDocuments.removeWhere((doc) => doc['id'] == document['id']);
      _filterDocuments();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Document deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _allDocuments.add(document);
              _filterDocuments();
            });
          },
        ),
      ),
    );
  }

  void _openUploadBottomSheet() {
    Navigator.pushNamed(context, '/document-upload-bottom-sheet');
  }

  int _getCategoryCount(String category) {
    if (category == 'All') return _allDocuments.length;
    return _allDocuments.where((doc) => doc['category'] == category).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Tab Bar
            Container(
              color: AppTheme.lightTheme.colorScheme.surface,
              child: TabBar(
                controller: _tabController,
                tabs: [
                  Tab(
                    icon: CustomIconWidget(
                      iconName: 'dashboard',
                      color: _tabController.index == 0
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 6.w,
                    ),
                    text: 'Dashboard',
                  ),
                  Tab(
                    icon: CustomIconWidget(
                      iconName: 'search',
                      color: _tabController.index == 1
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 6.w,
                    ),
                    text: 'Search',
                  ),
                  Tab(
                    icon: CustomIconWidget(
                      iconName: 'settings',
                      color: _tabController.index == 2
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 6.w,
                    ),
                    text: 'Settings',
                  ),
                ],
              ),
            ),

            // Tab Bar View
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Dashboard Tab
                  _buildDashboardTab(),

                  // Search Tab
                  _buildSearchTab(),

                  // Settings Tab
                  _buildSettingsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              onPressed: _openUploadBottomSheet,
              child: CustomIconWidget(
                iconName: 'add',
                color: Colors.white,
                size: 7.w,
              ),
            )
          : null,
    );
  }

  Widget _buildDashboardTab() {
    return RefreshIndicator(
      onRefresh: _refreshDocuments,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: DashboardHeaderWidget(
              userName: _userData['name'],
              totalDocuments: _allDocuments.length,
              userAvatarUrl: _userData['avatarUrl'],
              onProfileTap: () {
                Navigator.pushNamed(context, '/google-sign-in-screen');
              },
            ),
          ),

          // Search Bar
          SliverToBoxAdapter(
            child: SearchBarWidget(
              onSearchChanged: (query) {
                _searchQuery = query;
                _filterDocuments();
              },
              isCollapsed: _isSearchCollapsed,
              onFilterTap: () {
                // Show filter options
              },
            ),
          ),

          // Category Filters
          SliverToBoxAdapter(
            child: Container(
              height: 8.h,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return CategoryFilterChipWidget(
                    category: category,
                    count: _getCategoryCount(category),
                    isSelected: _selectedCategory == category,
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                      _filterDocuments();
                    },
                  );
                },
              ),
            ),
          ),

          // Documents Grid or Empty State
          _filteredDocuments.isEmpty
              ? SliverFillRemaining(
                  child: EmptyStateWidget(
                    onAddDocument: _openUploadBottomSheet,
                  ),
                )
              : SliverPadding(
                  padding: EdgeInsets.all(4.w),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: MediaQuery.of(context).orientation ==
                              Orientation.portrait
                          ? 2
                          : 3,
                      crossAxisSpacing: 3.w,
                      mainAxisSpacing: 3.w,
                      childAspectRatio: 0.75,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final document = _filteredDocuments[index];
                        return DocumentCardWidget(
                          document: document,
                          onTap: () {
                            Navigator.pushNamed(
                                context, '/document-preview-screen');
                          },
                          onLongPress: () {
                            HapticFeedback.mediumImpact();
                            _showDocumentContextMenu(document);
                          },
                          onDelete: () => _deleteDocument(document),
                        );
                      },
                      childCount: _filteredDocuments.length,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildSearchTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'search',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 20.w,
          ),
          SizedBox(height: 4.h),
          Text(
            'Advanced Search',
            style: AppTheme.lightTheme.textTheme.headlineSmall,
          ),
          SizedBox(height: 2.h),
          Text(
            'Search functionality will be available soon',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: EdgeInsets.all(4.w),
      children: [
        // Profile Section
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 15.w,
                height: 15.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: CustomImageWidget(
                    imageUrl: _userData['avatarUrl'],
                    width: 15.w,
                    height: 15.w,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _userData['name'],
                      style: AppTheme.lightTheme.textTheme.titleMedium,
                    ),
                    Text(
                      _userData['email'],
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CustomIconWidget(
                iconName: 'edit',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
            ],
          ),
        ),

        SizedBox(height: 4.h),

        // Settings Options
        _buildSettingsItem('security', 'App Lock Setup', () {
          Navigator.pushNamed(context, '/app-lock-setup-screen');
        }),
        _buildSettingsItem('cloud_sync', 'Sync Settings', () {}),
        _buildSettingsItem('notifications', 'Notifications', () {}),
        _buildSettingsItem('storage', 'Storage Management', () {}),
        _buildSettingsItem('help', 'Help & Support', () {}),
        _buildSettingsItem('info', 'About', () {}),

        SizedBox(height: 4.h),

        // Sign Out
        Container(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/google-sign-in-screen',
                (route) => false,
              );
            },
            icon: CustomIconWidget(
              iconName: 'logout',
              color: AppTheme.lightTheme.colorScheme.error,
              size: 5.w,
            ),
            label: Text(
              'Sign Out',
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsItem(String iconName, String title, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: ListTile(
        leading: CustomIconWidget(
          iconName: iconName,
          color: AppTheme.lightTheme.colorScheme.primary,
          size: 6.w,
        ),
        title: Text(
          title,
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        trailing: CustomIconWidget(
          iconName: 'chevron_right',
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 5.w,
        ),
        onTap: onTap,
        tileColor: AppTheme.lightTheme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
