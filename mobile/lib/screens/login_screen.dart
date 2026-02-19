import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../core/services/auth_service.dart';
import '../widgets/glass_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOTP() async {
    final phone = _phoneController.text.trim();
    
    if (phone.length != 10) {
      setState(() => _errorMessage = 'Please enter valid 10-digit phone number');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await AuthService.sendOTP('+91$phone');
      setState(() {
        _otpSent = true;
        _isLoading = false;
      });
      
      HapticFeedback.lightImpact();
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to send OTP: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _verifyOTP() async {
    final phone = _phoneController.text.trim();
    final otp = _otpController.text.trim();

    if (otp.length != 6) {
      setState(() => _errorMessage = 'Please enter 6-digit OTP');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await AuthService.verifyOTP(
        phoneNumber: '+91$phone',
        otp: otp,
      );

      HapticFeedback.mediumImpact();

      // Check if user profile exists (new user vs existing)
      final profile = AuthService.getCurrentProfile();
      
      if (profile == null) {
        // New user - navigate to signup
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/signup');
        }
      } else {
        // Existing user - go to dashboard
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Invalid OTP: ${e.toString()}';
        _isLoading = false;
      });
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo & Title
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.neonEmerald.withOpacity(0.3),
                        AppTheme.electricPurple.withOpacity(0.3),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonEmerald.withOpacity(0.5),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    size: 60,
                    color: AppTheme.neonEmerald,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [AppTheme.neonEmerald, AppTheme.electricPurple],
                  ).createShader(bounds),
                  child: Text(
                    'CivilAura',
                    style: GoogleFonts.outfit(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                
                Text(
                  'Master Civil Engineering',
                  style: GoogleFonts.dmSans(
                    fontSize: 16,
                    color: Colors.white60,
                  ),
                ),
                
                const SizedBox(height: 48),
                
                // Login Card
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _otpSent ? 'Enter OTP' : 'Login',
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      Text(
                        _otpSent
                            ? 'Enter the 6-digit code sent to +91${_phoneController.text}'
                            : 'Enter your phone number to continue',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: Colors.white60,
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Phone number field
                      if (!_otpSent) ...[
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          style: GoogleFonts.dmSans(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.05),
                            prefixIcon: const Icon(Icons.phone, color: AppTheme.neonEmerald),
                            prefixText: '+91 ',
                            prefixStyle: GoogleFonts.dmSans(color: Colors.white60),
                            hintText: '9876543210',
                            hintStyle: GoogleFonts.dmSans(color: Colors.white30),
                            counterText: '',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                      
                      // OTP field
                      if (_otpSent) ...[
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.jetBrainsMono(
                            color: Colors.white,
                            fontSize: 24,
                            letterSpacing: 8,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.05),
                            hintText: '000000',
                            hintStyle: GoogleFonts.jetBrainsMono(
                              color: Colors.white30,
                              letterSpacing: 8,
                            ),
                            counterText: '',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Resend OTP
                        TextButton(
                          onPressed: _isLoading ? null : _sendOTP,
                          child: Text(
                            'Resend OTP',
                            style: GoogleFonts.dmSans(
                              color: AppTheme.neonEmerald,
                            ),
                          ),
                        ),
                      ],
                      
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: GoogleFonts.dmSans(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 24),
                      
                      // Submit button
                      ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : (_otpSent ? _verifyOTP : _sendOTP),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.neonEmerald,
                          foregroundColor: AppTheme.deepSpaceBlue,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.deepSpaceBlue,
                                ),
                              )
                            : Text(
                                _otpSent ? 'Verify & Login' : 'Send OTP',
                                style: GoogleFonts.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                      
                      if (_otpSent) ...[
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _otpSent = false;
                              _otpController.clear();
                              _errorMessage = null;
                            });
                          },
                          child: Text(
                            'Change Phone Number',
                            style: GoogleFonts.dmSans(color: Colors.white60),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
