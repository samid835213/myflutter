import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

enum DocumentType { pdf, image, text, other }
enum DocumentCategory { identity, financial, medical, legal, insurance, education, other }

class DocumentModel {
  final String id;
  final String name;
  final String path;
  final DocumentType type;
  final DocumentCategory category;
  final int size;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final bool isEncrypted;
  final bool isLocked;
  final String? thumbnailPath;
  final Map<String, dynamic> metadata;

  DocumentModel({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    required this.category,
    required this.size,
    required this.createdAt,
    required this.modifiedAt,
    this.isEncrypted = true,
    this.isLocked = false,
    this.thumbnailPath,
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'type': type.toString(),
      'category': category.toString(),
      'size': size,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'modifiedAt': modifiedAt.millisecondsSinceEpoch,
      'isEncrypted': isEncrypted,
      'isLocked': isLocked,
      'thumbnailPath': thumbnailPath,
      'metadata': metadata,
    };
  }

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'],
      name: json['name'],
      path: json['path'],
      type: DocumentType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => DocumentType.other,
      ),
      category: DocumentCategory.values.firstWhere(
        (e) => e.toString() == json['category'],
        orElse: () => DocumentCategory.other,
      ),
      size: json['size'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
      modifiedAt: DateTime.fromMillisecondsSinceEpoch(json['modifiedAt']),
      isEncrypted: json['isEncrypted'] ?? true,
      isLocked: json['isLocked'] ?? false,
      thumbnailPath: json['thumbnailPath'],
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }
}

class DocumentService {
  static final DocumentService _instance = DocumentService._internal();
  factory DocumentService() => _instance;
  DocumentService._internal();

  final ImagePicker _imagePicker = ImagePicker();
  List<CameraDescription>? _cameras;

  // Initialize cameras
  Future<void> initializeCameras() async {
    try {
      _cameras = await availableCameras();
    } catch (e) {
      print('Error initializing cameras: $e');
    }
  }

  // Get all documents
  Future<List<DocumentModel>> getAllDocuments() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final documentsJson = prefs.getStringList('documents') ?? [];
      
      return documentsJson
          .map((json) => DocumentModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      print('Error getting documents: $e');
      return [];
    }
  }

  // Save document
  Future<bool> saveDocument(DocumentModel document) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final documents = await getAllDocuments();
      
      // Remove existing document with same ID
      documents.removeWhere((doc) => doc.id == document.id);
      
      // Add new document
      documents.add(document);
      
      // Save to preferences
      final documentsJson = documents
          .map((doc) => jsonEncode(doc.toJson()))
          .toList();
      
      await prefs.setStringList('documents', documentsJson);
      return true;
    } catch (e) {
      print('Error saving document: $e');
      return false;
    }
  }

  // Delete document
  Future<bool> deleteDocument(String documentId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final documents = await getAllDocuments();
      
      // Find and remove document
      final documentToDelete = documents.firstWhere(
        (doc) => doc.id == documentId,
        orElse: () => throw Exception('Document not found'),
      );
      
      // Delete physical file
      final file = File(documentToDelete.path);
      if (await file.exists()) {
        await file.delete();
      }
      
      // Delete thumbnail if exists
      if (documentToDelete.thumbnailPath != null) {
        final thumbnailFile = File(documentToDelete.thumbnailPath!);
        if (await thumbnailFile.exists()) {
          await thumbnailFile.delete();
        }
      }
      
      // Remove from list
      documents.removeWhere((doc) => doc.id == documentId);
      
      // Save updated list
      final documentsJson = documents
          .map((doc) => jsonEncode(doc.toJson()))
          .toList();
      
      await prefs.setStringList('documents', documentsJson);
      return true;
    } catch (e) {
      print('Error deleting document: $e');
      return false;
    }
  }

  // Scan document with camera
  Future<DocumentModel?> scanDocument({
    required String name,
    required DocumentCategory category,
  }) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );
      
      if (image == null) return null;
      
      // Process and save the scanned image
      return await _processAndSaveImage(
        imagePath: image.path,
        name: name,
        category: category,
      );
    } catch (e) {
      print('Error scanning document: $e');
      return null;
    }
  }

  // Pick document from gallery
  Future<DocumentModel?> pickFromGallery({
    required String name,
    required DocumentCategory category,
  }) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      
      if (image == null) return null;
      
      return await _processAndSaveImage(
        imagePath: image.path,
        name: name,
        category: category,
      );
    } catch (e) {
      print('Error picking from gallery: $e');
      return null;
    }
  }

  // Process and save image
  Future<DocumentModel?> _processAndSaveImage({
    required String imagePath,
    required String name,
    required DocumentCategory category,
  }) async {
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      
      // Generate unique ID
      final documentId = _generateDocumentId();
      
      // Get app documents directory
      final documentsDir = await _getDocumentsDirectory();
      
      // Create secure file path
      final fileName = '${documentId}_${name.replaceAll(' ', '_')}.jpg';
      final secureFilePath = '${documentsDir.path}/$fileName';
      
      // Encrypt and save file
      final encryptedBytes = await _encryptData(bytes);
      final secureFile = File(secureFilePath);
      await secureFile.writeAsBytes(encryptedBytes);
      
      // Generate thumbnail
      final thumbnailPath = await _generateThumbnail(bytes, documentId);
      
      // Create document model
      final document = DocumentModel(
        id: documentId,
        name: name,
        path: secureFilePath,
        type: DocumentType.image,
        category: category,
        size: bytes.length,
        createdAt: DateTime.now(),
        modifiedAt: DateTime.now(),
        isEncrypted: true,
        thumbnailPath: thumbnailPath,
        metadata: {
          'originalPath': imagePath,
          'fileExtension': 'jpg',
          'userId': FirebaseAuth.instance.currentUser?.uid,
        },
      );
      
      // Save document metadata
      await saveDocument(document);
      
      return document;
    } catch (e) {
      print('Error processing image: $e');
      return null;
    }
  }

  // Get documents directory
  Future<Directory> _getDocumentsDirectory() async {
    // This would typically use path_provider package
    // For now, using a simple implementation
    final directory = Directory('/data/data/com.securevault.app/documents');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  // Generate unique document ID
  String _generateDocumentId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp * 1000 + (timestamp % 1000)).toString();
    return 'doc_$random';
  }

  // Encrypt data
  Future<Uint8List> _encryptData(Uint8List data) async {
    // Simple XOR encryption for demo
    // In production, use proper AES encryption
    final key = await _getEncryptionKey();
    final encrypted = Uint8List(data.length);
    
    for (int i = 0; i < data.length; i++) {
      encrypted[i] = data[i] ^ key[i % key.length];
    }
    
    return encrypted;
  }

  // Decrypt data
  Future<Uint8List> _decryptData(Uint8List encryptedData) async {
    // Simple XOR decryption for demo
    // In production, use proper AES decryption
    final key = await _getEncryptionKey();
    final decrypted = Uint8List(encryptedData.length);
    
    for (int i = 0; i < encryptedData.length; i++) {
      decrypted[i] = encryptedData[i] ^ key[i % key.length];
    }
    
    return decrypted;
  }

  // Get encryption key
  Future<List<int>> _getEncryptionKey() async {
    final prefs = await SharedPreferences.getInstance();
    final keyString = prefs.getString('encryption_key');
    
    if (keyString != null) {
      return base64Decode(keyString);
    }
    
    // Generate new key
    final key = List.generate(32, (index) => DateTime.now().millisecondsSinceEpoch % 256);
    await prefs.setString('encryption_key', base64Encode(key));
    return key;
  }

  // Generate thumbnail
  Future<String?> _generateThumbnail(Uint8List imageBytes, String documentId) async {
    try {
      // For demo, just save a smaller version
      // In production, use image processing library
      final documentsDir = await _getDocumentsDirectory();
      final thumbnailPath = '${documentsDir.path}/thumb_$documentId.jpg';
      
      // Simple thumbnail generation (in production, resize the image)
      final thumbnailFile = File(thumbnailPath);
      await thumbnailFile.writeAsBytes(imageBytes.take(imageBytes.length ~/ 4).toList());
      
      return thumbnailPath;
    } catch (e) {
      print('Error generating thumbnail: $e');
      return null;
    }
  }

  // Get document file
  Future<Uint8List?> getDocumentFile(String documentId) async {
    try {
      final documents = await getAllDocuments();
      final document = documents.firstWhere(
        (doc) => doc.id == documentId,
        orElse: () => throw Exception('Document not found'),
      );
      
      final file = File(document.path);
      if (!await file.exists()) {
        throw Exception('Document file not found');
      }
      
      final encryptedBytes = await file.readAsBytes();
      
      if (document.isEncrypted) {
        return await _decryptData(encryptedBytes);
      } else {
        return encryptedBytes;
      }
    } catch (e) {
      print('Error getting document file: $e');
      return null;
    }
  }

  // Search documents
  Future<List<DocumentModel>> searchDocuments(String query) async {
    try {
      final documents = await getAllDocuments();
      
      if (query.isEmpty) return documents;
      
      final lowercaseQuery = query.toLowerCase();
      
      return documents.where((doc) {
        return doc.name.toLowerCase().contains(lowercaseQuery) ||
               doc.category.toString().toLowerCase().contains(lowercaseQuery) ||
               doc.metadata.values.any((value) => 
                 value.toString().toLowerCase().contains(lowercaseQuery));
      }).toList();
    } catch (e) {
      print('Error searching documents: $e');
      return [];
    }
  }

  // Filter documents by category
  Future<List<DocumentModel>> getDocumentsByCategory(DocumentCategory category) async {
    try {
      final documents = await getAllDocuments();
      return documents.where((doc) => doc.category == category).toList();
    } catch (e) {
      print('Error filtering documents: $e');
      return [];
    }
  }

  // Update document
  Future<bool> updateDocument(DocumentModel document) async {
    try {
      final updatedDocument = DocumentModel(
        id: document.id,
        name: document.name,
        path: document.path,
        type: document.type,
        category: document.category,
        size: document.size,
        createdAt: document.createdAt,
        modifiedAt: DateTime.now(),
        isEncrypted: document.isEncrypted,
        isLocked: document.isLocked,
        thumbnailPath: document.thumbnailPath,
        metadata: document.metadata,
      );
      
      return await saveDocument(updatedDocument);
    } catch (e) {
      print('Error updating document: $e');
      return false;
    }
  }

  // Get storage usage
  Future<Map<String, dynamic>> getStorageUsage() async {
    try {
      final documents = await getAllDocuments();
      final totalSize = documents.fold<int>(0, (sum, doc) => sum + doc.size);
      
      final categoryUsage = <DocumentCategory, int>{};
      for (final doc in documents) {
        categoryUsage[doc.category] = (categoryUsage[doc.category] ?? 0) + doc.size;
      }
      
      return {
        'totalDocuments': documents.length,
        'totalSize': totalSize,
        'categoryUsage': categoryUsage,
        'averageSize': documents.isNotEmpty ? totalSize / documents.length : 0,
      };
    } catch (e) {
      print('Error getting storage usage: $e');
      return {};
    }
  }

  // Export documents
  Future<bool> exportDocuments(List<String> documentIds, String exportPath) async {
    try {
      for (final documentId in documentIds) {
        final documentBytes = await getDocumentFile(documentId);
        if (documentBytes != null) {
          final documents = await getAllDocuments();
          final document = documents.firstWhere((doc) => doc.id == documentId);
          
          final exportFile = File('$exportPath/${document.name}');
          await exportFile.writeAsBytes(documentBytes);
        }
      }
      return true;
    } catch (e) {
      print('Error exporting documents: $e');
      return false;
    }
  }

  // Clear all documents
  Future<bool> clearAllDocuments() async {
    try {
      final documents = await getAllDocuments();
      
      // Delete all physical files
      for (final document in documents) {
        final file = File(document.path);
        if (await file.exists()) {
          await file.delete();
        }
        
        if (document.thumbnailPath != null) {
          final thumbnailFile = File(document.thumbnailPath!);
          if (await thumbnailFile.exists()) {
            await thumbnailFile.delete();
          }
        }
      }
      
      // Clear metadata
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('documents');
      await prefs.remove('encryption_key');
      
      return true;
    } catch (e) {
      print('Error clearing documents: $e');
      return false;
    }
  }
}

