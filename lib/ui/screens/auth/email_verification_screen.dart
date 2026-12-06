import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/app_state_provider.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;
  final VoidCallback onVerified;
  final OtpType otpType;

  const EmailVerificationScreen({
    super.key,
    required this.email,
    required this.onVerified,
    this.otpType = OtpType.email,
  });

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _resendCooldown = 30;
  Timer? _cooldownTimer;
  bool _isVerifying = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _startCooldownTimer();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCooldownTimer() {
    _resendCooldown = 30;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCooldown > 0) {
        setState(() => _resendCooldown--);
      } else {
        timer.cancel();
      }
    });
  }

  String get _enteredOtp => _otpControllers.map((c) => c.text).join();

  void _verifyOtp() async {
    final isBangla = Provider.of<AppStateProvider>(context, listen: false).isBangla;
    final otp = _enteredOtp;
    if (otp.length != 6) {
      setState(() {
        _errorMessage = isBangla
            ? 'অনুগ্রহ করে সম্পূর্ণ ৬-ডিজিটের কোড লিখুন'
            : 'Please enter the complete 6-digit verification code';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      // Direct Supabase verifyOTP call
      await Supabase.instance.client.auth.verifyOTP(
        email: widget.email.trim().toLowerCase(),
        token: otp.trim(),
        type: widget.otpType,
      );

      final accountProvider = Provider.of<AccountProvider>(context, listen: false);
      await accountProvider.markEmailVerified(widget.email.trim().toLowerCase());
      await accountProvider.syncRoleFromSupabase();

      if (mounted) {
        setState(() {
          _successMessage = isBangla
              ? 'জিমেইল ভেরিফিকেশন সফল হয়েছে!'
              : 'Gmail verification successful!';
        });

        await Future.delayed(const Duration(milliseconds: 600));
        widget.onVerified();
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
          _isVerifying = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isVerifying = false;
        });
      }
    }
  }

  void _resendOtp() async {
    if (_resendCooldown > 0) return;

    final isBangla = Provider.of<AppStateProvider>(context, listen: false).isBangla;

    setState(() {
      _errorMessage = null;
    });

    try {
      // Direct Supabase resend for signup or OTP login
      final cleanEmail = widget.email.trim().toLowerCase();
      if (widget.otpType == OtpType.signup) {
        await Supabase.instance.client.auth.resend(
          type: OtpType.signup,
          email: cleanEmail,
        );
      } else {
        await Supabase.instance.client.auth.signInWithOtp(
          email: cleanEmail,
          shouldCreateUser: false,
        );
      }
      _startCooldownTimer();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isBangla
                  ? 'আপনার Gmail-এ একটি নতুন ৬-ডিজিটের ভেরিফিকেশন কোড পাঠানো হয়েছে।'
                  : 'A new 6-digit verification code has been sent to your Gmail.',
            ),
            backgroundColor: AppColors.accentCyan,
          ),
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isBangla ? 'জিমেইল যাচাইকরণ' : 'Gmail Verification'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryLight.withOpacity(0.12),
                  border: Border.all(color: AppColors.primaryLight.withOpacity(0.3), width: 2),
                ),
                child: const Icon(Icons.mark_email_read_outlined, size: 54, color: AppColors.primaryLight),
              ),
              const SizedBox(height: 24),
              Text(
                isBangla ? 'আপনার ইমেইল যাচাই করুন' : 'Verify Your Email Address',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                isBangla
                    ? 'আমরা একটি ৬-ডিজিটের ওটিপি যাচাই কোড পাঠিয়েছি আপনার জিমেইল ঠিকানায়:'
                    : 'We have sent a 6-digit OTP verification code to your Gmail address:',
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.accentCyan.withOpacity(0.4)),
                ),
                child: Text(
                  widget.email,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentCyan),
                ),
              ),
              const SizedBox(height: 32),

              // OTP Input Boxes (6-digit responsive layout)
              LayoutBuilder(
                builder: (context, constraints) {
                  final totalGaps = 5 * 8.0;
                  final boxWidth = ((constraints.maxWidth - totalGaps) / 6).clamp(36.0, 48.0);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: boxWidth,
                        height: 54,
                        child: TextFormField(
                          controller: _otpControllers[index],
                          focusNode: _focusNodes[index],
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          style: TextStyle(
                            fontSize: boxWidth < 40 ? 18 : 20,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            contentPadding: EdgeInsets.zero,
                            filled: true,
                            fillColor: theme.cardColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: theme.dividerColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.primaryLight, width: 2),
                            ),
                          ),
                          onChanged: (val) {
                            if (val.isNotEmpty && index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            } else if (val.isEmpty && index > 0) {
                              _focusNodes[index - 1].requestFocus();
                            }
                            if (_enteredOtp.length == 6) {
                              _verifyOtp();
                            }
                          },
                        ),
                      );
                    }),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Error or Success message
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              if (_successMessage != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _successMessage!,
                          style: const TextStyle(color: Colors.greenAccent, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              // Verify Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryLight,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isVerifying
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          isBangla ? 'যাচাই করুন ও প্রবেশ করুন' : 'Verify & Continue',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // Resend OTP with cooldown
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    isBangla ? 'কোড পাননি?' : "Didn't receive the code? ",
                    style: TextStyle(color: theme.textTheme.bodySmall?.color),
                  ),
                  TextButton(
                    onPressed: _resendCooldown == 0 ? _resendOtp : null,
                    child: Text(
                      _resendCooldown > 0
                          ? '${isBangla ? "পুনরায় পাঠান" : "Resend"} (${_resendCooldown}s)'
                          : (isBangla ? 'পুনরায় কোড পাঠান' : 'Resend Code'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _resendCooldown > 0 ? Colors.grey : AppColors.primaryLight,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
