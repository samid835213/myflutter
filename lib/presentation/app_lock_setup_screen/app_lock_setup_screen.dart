import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/auto_lock_timer_widget.dart';
import './widgets/biometric_toggle_widget.dart';
import './widgets/password_input_widget.dart';
import './widgets/pattern_input_widget.dart';
import './widgets/pin_input_widget.dart';
import './widgets/security_method_selector.dart';

class AppLockSetupScreen extends StatefulWidget {
  const AppLockSetupScreen({Key? key}) : super(key: key);

  @override
  State<AppLockSetupScreen> createState() => _AppLockSetupScreenState();
}

class _AppLockSetupScreenState extends State<AppLockSetupScreen> {
  String _selectedMethod = 'PIN';
  String _pin = '';
  String _confirmPin = '';
  List<int> _pattern = [];
  List<int> _confirmPattern = [];
  String _password = '';
  String _confirmPassword = '';
  bool _isConfirmMode = false;
  bool _isBiometricEnabled = false;
  bool _isBiometricAvailable = true; // Mock availability
  String _selectedTimer = 'immediate';
  String? _errorMessage;
  bool _showInfoDismissed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 2.h),

              // Progress Indicator
              _buildProgressIndicator(),

              SizedBox(height: 3.h),

              // Header Section
              _buildHeaderSection(),

              SizedBox(height: 4.h),

              // Security Method Selector
              SecurityMethodSelector(
                selectedMethod: _selectedMethod,
                onMethodChanged: _onMethodChanged,
              ),

              SizedBox(height: 4.h),

              // Input Section
              _buildInputSection(),

              SizedBox(height: 4.h),

              // Biometric Toggle
              BiometricToggleWidget(
                isBiometricEnabled: _isBiometricEnabled,
                onBiometricToggle: _onBiometricToggle,
                isBiometricAvailable: _isBiometricAvailable,
              ),

              SizedBox(height: 3.h),

              // Auto Lock Timer
              AutoLockTimerWidget(
                selectedTimer: _selectedTimer,
                onTimerChanged: (timer) {
                  setState(() {
                    _selectedTimer = timer;
                  });
                },
              ),

              SizedBox(height: 4.h),

              // Action Buttons
              _buildActionButtons(),

              SizedBox(height: 3.h),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: CustomIconWidget(
          iconName: 'arrow_back',
          color: AppTheme.lightTheme.colorScheme.onSurface,
          size: 24,
        ),
      ),
      title: Text(
        'ऐप लॉक सेटअप',
        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      width: 90.w,
      child: Column(
        children: [
          Row(
            children: [
              // Step 1 - Completed
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.lightTheme.colorScheme.secondary,
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'check',
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),

              // Line 1
              Expanded(
                child: Container(
                  height: 2,
                  color: AppTheme.lightTheme.colorScheme.secondary,
                ),
              ),

              // Step 2 - Current
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.lightTheme.primaryColor,
                ),
                child: Center(
                  child: Text(
                    '2',
                    style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              // Line 2
              Expanded(
                child: Container(
                  height: 2,
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                ),
              ),

              // Step 3 - Pending
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                ),
                child: Center(
                  child: Text(
                    '3',
                    style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'साइन इन',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.secondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'ऐप लॉक',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'सुरक्षा टिप्स',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      children: [
        // Main Icon
        Container(
          width: 20.w,
          height: 20.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
          ),
          child: Center(
            child: CustomIconWidget(
              iconName: 'security',
              color: AppTheme.lightTheme.primaryColor,
              size: 40,
            ),
          ),
        ),

        SizedBox(height: 3.h),

        // Title
        Text(
          'अतिरिक्त सुरक्षा जोड़ें',
          style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 1.h),

        // Subtitle
        Text(
          'अपने संवेदनशील दस्तावेजों को PIN, Pattern या Password से सुरक्षित रखें',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),

        // Info Banner (dismissible)
        if (!_showInfoDismissed) ...[
          SizedBox(height: 3.h),
          Container(
            width: 90.w,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'info',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 20,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    'यह आपके Google खाते के अतिरिक्त एक अलग सुरक्षा परत है',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.primaryColor,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showInfoDismissed = true;
                    });
                  },
                  child: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInputSection() {
    if (_selectedMethod == 'PIN') {
      return PinInputWidget(
        pin: _isConfirmMode ? _confirmPin : _pin,
        onPinChanged: (pin) {
          setState(() {
            if (_isConfirmMode) {
              _confirmPin = pin;
            } else {
              _pin = pin;
            }
            _errorMessage = null;
          });
        },
        isConfirmMode: _isConfirmMode,
        errorMessage: _errorMessage,
      );
    } else if (_selectedMethod == 'Pattern') {
      return PatternInputWidget(
        pattern: _isConfirmMode ? _confirmPattern : _pattern,
        onPatternChanged: (pattern) {
          setState(() {
            if (_isConfirmMode) {
              _confirmPattern = pattern;
            } else {
              _pattern = pattern;
            }
            _errorMessage = null;
          });
        },
        isConfirmMode: _isConfirmMode,
        errorMessage: _errorMessage,
      );
    } else {
      return PasswordInputWidget(
        password: _isConfirmMode ? _confirmPassword : _password,
        onPasswordChanged: (password) {
          setState(() {
            if (_isConfirmMode) {
              _confirmPassword = password;
            } else {
              _password = password;
            }
            _errorMessage = null;
          });
        },
        isConfirmMode: _isConfirmMode,
        errorMessage: _errorMessage,
      );
    }
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Continue Button
        SizedBox(
          width: 90.w,
          height: 6.h,
          child: ElevatedButton(
            onPressed: _canContinue() ? _onContinue : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _canContinue()
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
              foregroundColor: Colors.white,
              elevation: _canContinue() ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _isConfirmMode ? 'पूरा करें' : 'जारी रखें',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        SizedBox(height: 2.h),

        // Skip Button
        if (!_isConfirmMode)
          TextButton(
            onPressed: _showSkipWarning,
            child: Text(
              'अभी के लिए छोड़ें',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  void _onMethodChanged(String method) {
    setState(() {
      _selectedMethod = method;
      _isConfirmMode = false;
      _pin = '';
      _confirmPin = '';
      _pattern = [];
      _confirmPattern = [];
      _password = '';
      _confirmPassword = '';
      _errorMessage = null;
    });
  }

  void _onBiometricToggle(bool value) {
    setState(() {
      _isBiometricEnabled = value;
    });

    if (value) {
      // Mock biometric enrollment
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('बायोमेट्रिक प्रमाणीकरण सक्षम किया गया'),
          backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        ),
      );
    }
  }

  bool _canContinue() {
    if (_selectedMethod == 'PIN') {
      if (_isConfirmMode) {
        return _confirmPin.length >= 4;
      } else {
        return _pin.length >= 4;
      }
    } else if (_selectedMethod == 'Pattern') {
      if (_isConfirmMode) {
        return _confirmPattern.length >= 4;
      } else {
        return _pattern.length >= 4;
      }
    } else {
      if (_isConfirmMode) {
        return _confirmPassword.length >= 8;
      } else {
        return _password.length >= 8;
      }
    }
  }

  void _onContinue() {
    if (!_isConfirmMode) {
      // Switch to confirm mode
      setState(() {
        _isConfirmMode = true;
        _errorMessage = null;
      });
    } else {
      // Validate confirmation
      bool isValid = false;

      if (_selectedMethod == 'PIN') {
        isValid = _pin == _confirmPin;
        if (!isValid) {
          setState(() {
            _errorMessage = 'PIN मैच नहीं हो रहा। कृपया दोबारा कोशिश करें।';
          });
        }
      } else if (_selectedMethod == 'Pattern') {
        isValid = _pattern.toString() == _confirmPattern.toString();
        if (!isValid) {
          setState(() {
            _errorMessage = 'Pattern मैच नहीं हो रहा। कृपया दोबारा कोशिश करें।';
          });
        }
      } else {
        isValid = _password == _confirmPassword;
        if (!isValid) {
          setState(() {
            _errorMessage =
                'Password मैच नहीं हो रहा। कृपया दोबारा कोशिश करें।';
          });
        }
      }

      if (isValid) {
        // Navigate to document dashboard
        HapticFeedback.lightImpact();
        Navigator.pushReplacementNamed(context, '/document-dashboard-screen');
      } else {
        // Reset confirm mode on error
        setState(() {
          _isConfirmMode = false;
          _confirmPin = '';
          _confirmPattern = [];
          _confirmPassword = '';
        });
      }
    }
  }

  void _showSkipWarning() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'warning',
                color: Color(0xFFF57C00),
                size: 24,
              ),
              SizedBox(width: 3.w),
              Text(
                'सुरक्षा चेतावनी',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Text(
            'ऐप लॉक के बिना आपके संवेदनशील दस्तावेज असुरक्षित रह सकते हैं। क्या आप वाकई बिना अतिरिक्त सुरक्षा के आगे बढ़ना चाहते हैं?',
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'वापस जाएं',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(
                    context, '/document-dashboard-screen');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFF57C00),
                foregroundColor: Colors.white,
              ),
              child: Text(
                'छोड़ें',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
