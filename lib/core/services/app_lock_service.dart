import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

enum LockType { pin, password, pattern, biometric }

class AppLockService {
  static final AppLockService _instance = AppLockService._internal();
  factory AppLockService() => _instance;
  AppLockService._internal();

  static const String _lockTypeKey = 'app_lock_type';
  static const String _lockDataKey = 'app_lock_data';
  static const String _lockEnabledKey = 'app_lock_enabled';
  static const String _autoLockTimeKey = 'auto_lock_time';
  static const String _lastActiveTimeKey = 'last_active_time';
  static const String _failedAttemptsKey = 'failed_attempts';
  static const String _lockoutTimeKey = 'lockout_time';

  // Check if app lock is enabled
  Future<bool> isAppLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_lockEnabledKey) ?? false;
  }

  // Get current lock type
  Future<LockType?> getLockType() async {
    final prefs = await SharedPreferences.getInstance();
    final lockTypeString = prefs.getString(_lockTypeKey);
    if (lockTypeString == null) return null;
    
    return LockType.values.firstWhere(
      (type) => type.toString() == lockTypeString,
      orElse: () => LockType.pin,
    );
  }

  // Set up PIN lock
  Future<bool> setupPinLock(String pin) async {
    if (pin.length < 4 || pin.length > 8) return false;
    
    final hashedPin = _hashData(pin);
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString(_lockTypeKey, LockType.pin.toString());
    await prefs.setString(_lockDataKey, hashedPin);
    await prefs.setBool(_lockEnabledKey, true);
    
    return true;
  }

  // Set up password lock
  Future<bool> setupPasswordLock(String password) async {
    if (password.length < 6) return false;
    
    final hashedPassword = _hashData(password);
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString(_lockTypeKey, LockType.password.toString());
    await prefs.setString(_lockDataKey, hashedPassword);
    await prefs.setBool(_lockEnabledKey, true);
    
    return true;
  }

  // Set up pattern lock
  Future<bool> setupPatternLock(List<int> pattern) async {
    if (pattern.length < 4) return false;
    
    final patternString = pattern.join(',');
    final hashedPattern = _hashData(patternString);
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString(_lockTypeKey, LockType.pattern.toString());
    await prefs.setString(_lockDataKey, hashedPattern);
    await prefs.setBool(_lockEnabledKey, true);
    
    return true;
  }

  // Enable biometric lock
  Future<bool> setupBiometricLock() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString(_lockTypeKey, LockType.biometric.toString());
    await prefs.setBool(_lockEnabledKey, true);
    
    return true;
  }

  // Verify PIN
  Future<bool> verifyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final storedHash = prefs.getString(_lockDataKey);
    if (storedHash == null) return false;
    
    final inputHash = _hashData(pin);
    final isValid = inputHash == storedHash;
    
    await _handleAuthAttempt(isValid);
    return isValid;
  }

  // Verify password
  Future<bool> verifyPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedHash = prefs.getString(_lockDataKey);
    if (storedHash == null) return false;
    
    final inputHash = _hashData(password);
    final isValid = inputHash == storedHash;
    
    await _handleAuthAttempt(isValid);
    return isValid;
  }

  // Verify pattern
  Future<bool> verifyPattern(List<int> pattern) async {
    final prefs = await SharedPreferences.getInstance();
    final storedHash = prefs.getString(_lockDataKey);
    if (storedHash == null) return false;
    
    final patternString = pattern.join(',');
    final inputHash = _hashData(patternString);
    final isValid = inputHash == storedHash;
    
    await _handleAuthAttempt(isValid);
    return isValid;
  }

  // Set auto-lock time (in minutes)
  Future<void> setAutoLockTime(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_autoLockTimeKey, minutes);
  }

  // Get auto-lock time
  Future<int> getAutoLockTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_autoLockTimeKey) ?? 5; // Default 5 minutes
  }

  // Update last active time
  Future<void> updateLastActiveTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastActiveTimeKey, DateTime.now().millisecondsSinceEpoch);
  }

  // Check if app should be locked
  Future<bool> shouldLockApp() async {
    if (!await isAppLockEnabled()) return false;
    
    final prefs = await SharedPreferences.getInstance();
    final lastActiveTime = prefs.getInt(_lastActiveTimeKey);
    if (lastActiveTime == null) return true;
    
    final autoLockTime = await getAutoLockTime();
    final now = DateTime.now().millisecondsSinceEpoch;
    final timeDifference = now - lastActiveTime;
    
    return timeDifference > (autoLockTime * 60 * 1000); // Convert minutes to milliseconds
  }

  // Get failed attempts count
  Future<int> getFailedAttempts() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_failedAttemptsKey) ?? 0;
  }

  // Check if app is in lockout
  Future<bool> isInLockout() async {
    final prefs = await SharedPreferences.getInstance();
    final lockoutTime = prefs.getInt(_lockoutTimeKey);
    if (lockoutTime == null) return false;
    
    final now = DateTime.now().millisecondsSinceEpoch;
    return now < lockoutTime;
  }

  // Get remaining lockout time in seconds
  Future<int> getRemainingLockoutTime() async {
    final prefs = await SharedPreferences.getInstance();
    final lockoutTime = prefs.getInt(_lockoutTimeKey);
    if (lockoutTime == null) return 0;
    
    final now = DateTime.now().millisecondsSinceEpoch;
    final remaining = (lockoutTime - now) ~/ 1000;
    return remaining > 0 ? remaining : 0;
  }

  // Disable app lock
  Future<void> disableAppLock() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lockTypeKey);
    await prefs.remove(_lockDataKey);
    await prefs.setBool(_lockEnabledKey, false);
    await prefs.remove(_failedAttemptsKey);
    await prefs.remove(_lockoutTimeKey);
  }

  // Reset failed attempts
  Future<void> resetFailedAttempts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_failedAttemptsKey);
    await prefs.remove(_lockoutTimeKey);
  }

  // Hash data using SHA-256
  String _hashData(String data) {
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Handle authentication attempt
  Future<void> _handleAuthAttempt(bool isValid) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (isValid) {
      // Reset failed attempts on successful authentication
      await prefs.remove(_failedAttemptsKey);
      await prefs.remove(_lockoutTimeKey);
      await updateLastActiveTime();
    } else {
      // Increment failed attempts
      final failedAttempts = await getFailedAttempts() + 1;
      await prefs.setInt(_failedAttemptsKey, failedAttempts);
      
      // Set lockout if too many failed attempts
      if (failedAttempts >= 5) {
        final lockoutDuration = _calculateLockoutDuration(failedAttempts);
        final lockoutTime = DateTime.now().millisecondsSinceEpoch + lockoutDuration;
        await prefs.setInt(_lockoutTimeKey, lockoutTime);
      }
    }
  }

  // Calculate lockout duration based on failed attempts
  int _calculateLockoutDuration(int failedAttempts) {
    if (failedAttempts >= 10) {
      return 30 * 60 * 1000; // 30 minutes
    } else if (failedAttempts >= 7) {
      return 15 * 60 * 1000; // 15 minutes
    } else {
      return 5 * 60 * 1000; // 5 minutes
    }
  }
}

