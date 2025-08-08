import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  static const MethodChannel _channel = MethodChannel('biometric_auth');

  // Check if biometric authentication is available
  Future<bool> isBiometricAvailable() async {
    try {
      final bool isAvailable = await _channel.invokeMethod('isBiometricAvailable');
      return isAvailable;
    } on PlatformException catch (e) {
      print('Biometric availability check error: $e');
      return false;
    }
  }

  // Get available biometric types
  Future<List<String>> getAvailableBiometrics() async {
    try {
      final List<dynamic> biometrics = await _channel.invokeMethod('getAvailableBiometrics');
      return biometrics.cast<String>();
    } on PlatformException catch (e) {
      print('Get available biometrics error: $e');
      return [];
    }
  }

  // Authenticate with biometrics
  Future<bool> authenticateWithBiometrics({
    required String reason,
    bool useErrorDialogs = true,
    bool stickyAuth = false,
  }) async {
    try {
      final bool isAuthenticated = await _channel.invokeMethod('authenticate', {
        'reason': reason,
        'useErrorDialogs': useErrorDialogs,
        'stickyAuth': stickyAuth,
      });
      return isAuthenticated;
    } on PlatformException catch (e) {
      print('Biometric authentication error: $e');
      return false;
    }
  }

  // Check if biometric is enabled for the app
  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('biometric_enabled') ?? false;
  }

  // Enable/disable biometric authentication
  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', enabled);
  }

  // Store biometric authentication timestamp
  Future<void> storeBiometricAuthTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_biometric_auth', DateTime.now().millisecondsSinceEpoch);
  }

  // Get last biometric authentication timestamp
  Future<DateTime?> getLastBiometricAuthTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt('last_biometric_auth');
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  // Check if biometric re-authentication is required
  Future<bool> isBiometricReAuthRequired({int timeoutMinutes = 5}) async {
    final lastAuth = await getLastBiometricAuthTimestamp();
    if (lastAuth == null) return true;
    
    final now = DateTime.now();
    final difference = now.difference(lastAuth).inMinutes;
    return difference >= timeoutMinutes;
  }

  // Clear biometric authentication data
  Future<void> clearBiometricData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('biometric_enabled');
    await prefs.remove('last_biometric_auth');
  }
}

