import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PasswordInputWidget extends StatefulWidget {
  final String password;
  final Function(String) onPasswordChanged;
  final bool isConfirmMode;
  final String? errorMessage;

  const PasswordInputWidget({
    Key? key,
    required this.password,
    required this.onPasswordChanged,
    this.isConfirmMode = false,
    this.errorMessage,
  }) : super(key: key);

  @override
  State<PasswordInputWidget> createState() => _PasswordInputWidgetState();
}

class _PasswordInputWidgetState extends State<PasswordInputWidget> {
  bool _isPasswordVisible = false;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = widget.password;
    _controller.addListener(() {
      widget.onPasswordChanged(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Password Input Field
        Container(
          width: 90.w,
          child: TextFormField(
            controller: _controller,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              labelText: widget.isConfirmMode
                  ? 'पासवर्ड की पुष्टि करें'
                  : 'पासवर्ड दर्ज करें',
              hintText: widget.isConfirmMode
                  ? 'पासवर्ड दोबारा टाइप करें'
                  : 'कम से कम 8 अक्षर का पासवर्ड',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'lock_outline',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
                child: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName:
                        _isPasswordVisible ? 'visibility_off' : 'visibility',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ),
              errorText: widget.errorMessage,
            ),
            style: AppTheme.lightTheme.textTheme.bodyLarge,
          ),
        ),

        SizedBox(height: 2.h),

        // Password Strength Indicator (only for initial setup)
        if (!widget.isConfirmMode) ...[
          Container(
            width: 90.w,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'पासवर्ड की मजबूती',
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 1.h),

                // Strength Bar
                Container(
                  width: double.infinity,
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _getPasswordStrength(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _getStrengthColor(),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 1.h),

                Text(
                  _getStrengthText(),
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: _getStrengthColor(),
                    fontWeight: FontWeight.w500,
                  ),
                ),

                SizedBox(height: 1.h),

                // Password Requirements
                ..._getPasswordRequirements().map((requirement) => Padding(
                      padding: EdgeInsets.only(bottom: 0.5.h),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: requirement['met']
                                ? 'check_circle'
                                : 'radio_button_unchecked',
                            color: requirement['met']
                                ? AppTheme.lightTheme.colorScheme.secondary
                                : AppTheme.lightTheme.colorScheme.outline,
                            size: 16,
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: Text(
                              requirement['text'],
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: requirement['met']
                                    ? AppTheme.lightTheme.colorScheme.onSurface
                                    : AppTheme.lightTheme.colorScheme
                                        .onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ],
    );
  }

  double _getPasswordStrength() {
    if (widget.password.isEmpty) return 0.0;

    int score = 0;
    if (widget.password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(widget.password)) score++;
    if (RegExp(r'[a-z]').hasMatch(widget.password)) score++;
    if (RegExp(r'[0-9]').hasMatch(widget.password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(widget.password)) score++;

    return score / 5.0;
  }

  Color _getStrengthColor() {
    double strength = _getPasswordStrength();
    if (strength < 0.3) return AppTheme.lightTheme.colorScheme.error;
    if (strength < 0.6) return Color(0xFFF57C00); // Warning color
    if (strength < 0.8) return Color(0xFF2E7D32); // Success color
    return AppTheme.lightTheme.colorScheme.secondary;
  }

  String _getStrengthText() {
    double strength = _getPasswordStrength();
    if (strength < 0.3) return 'कमजोर';
    if (strength < 0.6) return 'मध्यम';
    if (strength < 0.8) return 'अच्छा';
    return 'बहुत मजबूत';
  }

  List<Map<String, dynamic>> _getPasswordRequirements() {
    return [
      {
        'text': 'कम से कम 8 अक्षर',
        'met': widget.password.length >= 8,
      },
      {
        'text': 'एक बड़ा अक्षर (A-Z)',
        'met': RegExp(r'[A-Z]').hasMatch(widget.password),
      },
      {
        'text': 'एक छोटा अक्षर (a-z)',
        'met': RegExp(r'[a-z]').hasMatch(widget.password),
      },
      {
        'text': 'एक संख्या (0-9)',
        'met': RegExp(r'[0-9]').hasMatch(widget.password),
      },
      {
        'text': 'एक विशेष चिह्न (!@#\$%^&*)',
        'met': RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(widget.password),
      },
    ];
  }
}
