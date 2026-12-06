import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cse_pathfinder/core/constants/app_constants.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
import 'package:cse_pathfinder/providers/user_profile_provider.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/ui/widgets/app_logo.dart';
import 'package:cse_pathfinder/ui/widgets/language_switcher_button.dart';
import 'auth/email_verification_screen.dart';
import 'main_navigation_screen.dart';
import '../../providers/app_state_provider.dart';
class SplashOnboardingScreen extends StatefulWidget {
  final int initialPage;
  final bool initialLoginMode;

  const SplashOnboardingScreen({
    super.key,
    this.initialPage = 0,
    this.initialLoginMode = false,
  });

  @override
  State<SplashOnboardingScreen> createState() => _SplashOnboardingScreenState();
}

class _SplashOnboardingScreenState extends State<SplashOnboardingScreen> {
  late final PageController _pageController;
  late int _currentPage;

  // Mode: Sign Up vs Sign In
  late bool _isLoginMode;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(0, 3);
    _isLoginMode = widget.initialLoginMode;
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Selected Account Role (Public Registration: Student or Teacher only)
  UserRole _selectedRole = UserRole.student;

  // Student Form fields
  String _studentName = '';
  String _studentEmail = '';
  String _studentPassword = '';
  String _studentPreferredId = '';
  String _selectedLevel = '1st Year CSE';
  int _selectedSemester = 1;
  String _targetTrack = 'Software Engineer';
  String _studentInstitution = '';
  String _department = 'Department of Computer Science & Engineering';

  // Teacher Form fields
  String _teacherName = '';
  String _teacherEmail = '';
  String _teacherPassword = '';
  String _designation = '';
  String _institution = '';
  String _expertiseInput = '';
  String _bio = '';

  // Login Form fields
  String _loginEmail = '';
  String _loginPassword = '';
  bool _obscureLoginPassword = true;
  bool _obscureSignupPassword = true;
  String? _authError;
  bool _isSendingOtp = false;

  void _finishOnboarding() async {
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final profileProvider = Provider.of<UserProfileProvider>(context, listen: false);
    final isBangla = Provider.of<AppStateProvider>(context, listen: false).isBangla;

    setState(() => _authError = null);

    final targetName = (_selectedRole == UserRole.student ? _studentName : _teacherName).trim();
    final targetEmail = (_selectedRole == UserRole.student ? _studentEmail : _teacherEmail).trim().toLowerCase();
    final targetPassword = _selectedRole == UserRole.student ? _studentPassword : _teacherPassword;

    if (targetName.isEmpty) {
      setState(() {
        _authError = isBangla
            ? 'অনুগ্রহ করে আপনার পূর্ণ নাম লিখুন'
            : 'Please enter your full name';
      });
      return;
    }

    // Validate email format
    if (!AccountProvider.validateEmail(targetEmail)) {
      setState(() {
        _authError = isBangla
            ? 'অনুগ্রহ করে একটি সঠিক জিমেইল বা ইমেইল ঠিকানা দিন'
            : 'Please enter a valid Gmail or email address';
      });
      return;
    }

    // Validate password strength (required for password-based login)
    if (targetPassword.length < 6) {
      setState(() {
        _authError = isBangla
            ? 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে'
            : 'Password must be at least 6 characters long';
      });
      return;
    }

    String? normalizedStudentId;
    if (_selectedRole == UserRole.student) {
      final idError = AccountProvider.validateCustomStudentId(
        _studentPreferredId,
        isBangla: isBangla,
      );
      if (idError != null) {
        setState(() => _authError = idError);
        return;
      }
      normalizedStudentId = AccountProvider.normalizeCustomStudentId(
        _studentPreferredId,
      );
    }

    setState(() => _isSendingOtp = true);

    try {
      if (_selectedRole == UserRole.student && normalizedStudentId != null) {
        final isAvailable = await accountProvider.isStudentIdAvailableAsync(
          normalizedStudentId,
        );
        if (!isAvailable) {
          throw Exception(
            isBangla
                ? 'এই স্টুডেন্ট আইডি ($normalizedStudentId) ইতিমধ্যেই ব্যবহৃত হয়েছে। অন্য আইডি দিন।'
                : 'Student ID "$normalizedStudentId" is already in use. Please choose another ID.',
          );
        }
      }

      // 1. Create real Supabase Auth user with email + password
      //    (automatically sends 6-digit Confirm Signup OTP when email confirmation is enabled)
      final authResponse = await Supabase.instance.client.auth.signUp(
        email: targetEmail,
        password: targetPassword,
        data: {
          'name': targetName,
          'role': _selectedRole.name,
          'student_id': ?normalizedStudentId,
        },
      );

      if (authResponse.user?.identities != null &&
          authResponse.user!.identities!.isEmpty) {
        throw Exception(
          isBangla
              ? 'এই ইমেইল দিয়ে ইতিমধ্যেই একটি অ্যাকাউন্ট রয়েছে। অনুগ্রহ করে পাসওয়ার্ড দিয়ে লগইন করুন।'
              : 'An account with this email already exists. Please sign in with your password.',
        );
      }

      UserAccount user;
      if (_selectedRole == UserRole.student) {
        user = await accountProvider.registerAccount(
          role: UserRole.student,
          name: targetName,
          email: targetEmail,
          password: targetPassword,
          customStudentId: normalizedStudentId,
          academicLevel: _selectedLevel,
          semester: _selectedSemester,
          department: _department,
          targetCareerRole: _targetTrack,
          institution: _studentInstitution,
          sendSupabaseOtp: false,
        );

        await profileProvider.updateProfile(
          name: targetName,
          email: targetEmail,
          academicLevel: _selectedLevel,
          semester: _selectedSemester,
          targetCareerRole: _targetTrack,
        );
      } else {
        final expertiseList = _expertiseInput
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        user = await accountProvider.registerAccount(
          role: UserRole.teacher,
          name: targetName,
          email: targetEmail,
          password: targetPassword,
          designation: _designation,
          institution: _institution,
          expertise: expertiseList.isEmpty ? ['Computer Science'] : expertiseList,
          bio: _bio,
          sendSupabaseOtp: false,
        );
      }

      // If Supabase returned an active session immediately (Confirm Email OFF), enter app directly.
      if (authResponse.session != null) {
        await accountProvider.markEmailVerified(targetEmail);
        await StorageService.setHasOnboarded(true);
        if (mounted) {
          setState(() => _isSendingOtp = false);
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
            (route) => false,
          );
        }
        return;
      }

      // Otherwise verify the 6-digit Confirm Signup OTP once
      if (mounted) {
        setState(() => _isSendingOtp = false);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EmailVerificationScreen(
              email: user.email,
              otpType: OtpType.signup,
              onVerified: () async {
                await StorageService.setHasOnboarded(true);
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ),
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _isSendingOtp = false;
          _authError = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSendingOtp = false;
          _authError = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  void _handleLogin() async {
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final isBangla = Provider.of<AppStateProvider>(context, listen: false).isBangla;
    setState(() => _authError = null);

    final cleanEmail = _loginEmail.trim().toLowerCase();
    if (!AccountProvider.validateEmail(cleanEmail)) {
      setState(() => _authError = isBangla
          ? 'অনুগ্রহ করে আপনার সঠিক Gmail ঠিকানা দিন'
          : 'Please enter a valid Gmail address');
      return;
    }

    if (_loginPassword.isEmpty) {
      setState(() => _authError = isBangla
          ? 'অনুগ্রহ করে আপনার পাসওয়ার্ড দিন'
          : 'Please enter your password');
      return;
    }

    setState(() => _isSendingOtp = true);

    try {
      // 1. Authenticate directly with Supabase Email + Password (NO OTP required)
      //    Wrong or random passwords are strictly rejected by Supabase Auth.
      await Supabase.instance.client.auth.signInWithPassword(
        email: cleanEmail,
        password: _loginPassword,
      );

      // 2. Hydrate AccountProvider from Supabase profiles & connections
      await accountProvider.login(
        email: cleanEmail,
        password: _loginPassword,
        authenticateWithSupabase: false,
      );

      await StorageService.setHasOnboarded(true);

      if (mounted) {
        setState(() => _isSendingOtp = false);
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
          (route) => false,
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _isSendingOtp = false;
          _authError = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSendingOtp = false;
          _authError = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final emailCtrl = TextEditingController(text: _loginEmail);
    final otpCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final isBangla = Provider.of<AppStateProvider>(context, listen: false).isBangla;
    bool otpSent = false;
    String? dialogError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isBangla ? 'পাসওয়ার্ড পুনরুদ্ধার' : 'Reset Password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!otpSent) ...[
                  Text(
                    isBangla
                        ? 'আপনার নিবন্ধিত জিমেইল লিখুন। আমরা একটি ওটিপি রিসেট কোড পাঠাব।'
                        : 'Enter your registered Gmail to receive a password reset OTP.',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Gmail Address',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ] else ...[
                  Text(
                    isBangla
                        ? 'আমরা ${emailCtrl.text} এ কোড পাঠিয়েছি। ওটিপি এবং নতুন পাসওয়ার্ড দিন।'
                        : 'Verification OTP sent to ${emailCtrl.text}. Enter OTP and new password.',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: otpCtrl,
                    maxLength: 6,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isBangla ? '৬-ডিজিটের ওটিপি' : '6-Digit OTP',
                      counterText: '',
                      prefixIcon: const Icon(Icons.pin),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: newPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'New Password',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                if (dialogError != null) ...[
                  const SizedBox(height: 8),
                  Text(dialogError!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isBangla ? 'বাতিল' : 'Cancel')),
            ElevatedButton(
              onPressed: () async {
                final accountProvider = Provider.of<AccountProvider>(context, listen: false);
                try {
                  if (!otpSent) {
                    final sentOtp = await accountProvider.requestPasswordReset(email: emailCtrl.text);
                    setDialogState(() {
                      otpSent = true;
                      if (sentOtp.isNotEmpty) {
                        otpCtrl.text = sentOtp;
                      }
                      dialogError = null;
                    });
                  } else {
                    await accountProvider.resetPasswordWithOtp(
                      email: emailCtrl.text,
                      otp: otpCtrl.text,
                      newPassword: newPassCtrl.text,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Password updated successfully! You can now log in.'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                } catch (e) {
                  setDialogState(() {
                    dialogError = e.toString().replaceAll('Exception: ', '');
                  });
                }
              },
              child: Text(otpSent ? (isBangla ? 'পাসওয়ার্ড পরিবর্তন' : 'Update Password') : (isBangla ? 'ওটিপি কোড পাঠান' : 'Send OTP')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBangla = context.isBangla;

    final onboardingPages = [
      {
        'title': isBangla
            ? 'কম্পিউটার সায়েন্স কেবল কোডিং নয়, এক বিশাল মহাবিশ্ব'
            : 'Computer Science is Much Bigger Than Just Coding',
        'subtitle': isBangla
            ? 'এআই, ডিস্ট্রিবিউটেড সিস্টেমস, সাইবার সিকিউরিটি, অবকাঠামো এবং আন্তঃবিভাগীয় বিজ্ঞানের সমন্বিত নেটওয়ার্ক আবিষ্কার করুন।'
            : 'Discover the interconnected universe of AI, Systems, Cybersecurity, Infrastructure, and Interdisciplinary science.',
        'icon': Icons.public_outlined,
        'color': AppColors.primaryLight,
      },
      {
        'title': isBangla
            ? 'প্রতিটি গুরুত্বপূর্ণ শিল্পে সিএসই প্রফেশনালদের ভূমিকা'
            : 'Tech Roles in Every Vital Industry',
        'subtitle': isBangla
            ? 'হাসপাতাল, ফার্মাসিউটিক্যালস, সেন্ট্রাল ব্যাংক, টেলিকম ৫জি কোর, এভিয়েশন এবং কৃষিতে সফটওয়্যার ইঞ্জিনিয়ারিং অন্বেষণ করুন।'
            : 'Explore IT engineering in Hospitals, Pharmaceuticals, Central Banks, Telecom 5G cores, Aviation, and Agriculture.',
        'icon': Icons.hub_outlined,
        'color': AppColors.accentCyan,
      },
      {
        'title': isBangla
            ? 'গ্লোবাল স্কলারশিপ এবং বাংলাদেশ সরকারের সুযোগ-সুবিধা'
            : 'Global Education & Bangladesh Facilities',
        'subtitle': isBangla
            ? 'সম্পূর্ণ অর্থায়িত আন্তর্জাতিক স্কলারশিপ (DAAD, Erasmus Mundus, Fulbright) এবং স্থানীয় সরকারি উদ্যোগ (EDGE, iDEA, BCC) খুঁজুন।'
            : 'Access fully-funded global scholarships (DAAD, Erasmus Mundus, Fulbright) and local government initiatives (EDGE, iDEA, BCC).',
        'icon': Icons.school_outlined,
        'color': AppColors.accentAmber,
      },
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar with Logo & Language Switcher
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const AppLogo(size: 32),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.2,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                AppConstants.appFullName,
                                style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      const LanguageSwitcherButton(),
                      if (_currentPage < 3) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => _pageController.jumpToPage(3),
                          child: Text(context.tr('btn_skip')),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // PageView Slides
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  ...onboardingPages.map((page) => _buildSlide(page)).toList(),
                  _buildAccountSelectionSlide(),
                ],
              ),
            ),

            // Bottom Navigation & Dots
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Page Indicator Dots
                  Row(
                    children: List.generate(4, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? AppColors.primaryLight
                              : theme.dividerColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),

                  // Next / Launch Button
                  const SizedBox(width: 12),
                  Flexible(
                    child: ElevatedButton(
                      onPressed: _isSendingOtp
                          ? null
                          : () {
                              if (_currentPage < 3) {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );
                              } else {
                                if (_isLoginMode) {
                                  _handleLogin();
                                } else {
                                  _finishOnboarding();
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        backgroundColor: AppColors.primaryLight,
                      ),
                      child: _isSendingOtp
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _currentPage == 3
                                    ? (_isLoginMode
                                        ? (isBangla ? 'লগইন করুন' : 'Sign In')
                                        : (isBangla ? 'নিবন্ধন ও যাচাই করুন' : 'Register & Verify'))
                                    : context.tr('btn_continue'),
                                maxLines: 1,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(Map<String, dynamic> page) {
    final theme = Theme.of(context);
    final Color iconColor = page['color'] as Color;

    return Padding(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withOpacity(0.12),
              border: Border.all(color: iconColor.withOpacity(0.25), width: 1.5),
            ),
            child: Icon(page['icon'] as IconData, size: 72, color: iconColor),
          ),
          const SizedBox(height: 36),
          Text(
            page['title'] as String,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            page['subtitle'] as String,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.5,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSelectionSlide() {
    final theme = Theme.of(context);
    final isBangla = Provider.of<AppStateProvider>(context, listen: false).isBangla;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mode Switcher: Sign Up vs Sign In
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        isBangla ? 'নতুন অ্যাকাউন্ট খুলুন' : 'Create Account',
                        maxLines: 1,
                        style: TextStyle(fontWeight: !_isLoginMode ? FontWeight.bold : FontWeight.normal),
                      ),
                    ),
                  ),
                  selected: !_isLoginMode,
                  selectedColor: AppColors.primaryLight.withOpacity(0.2),
                  onSelected: (val) => setState(() => _isLoginMode = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        isBangla ? 'লগইন করুন' : 'Sign In',
                        maxLines: 1,
                        style: TextStyle(fontWeight: _isLoginMode ? FontWeight.bold : FontWeight.normal),
                      ),
                    ),
                  ),
                  selected: _isLoginMode,
                  selectedColor: AppColors.primaryLight.withOpacity(0.2),
                  onSelected: (val) => setState(() => _isLoginMode = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Error Display
          if (_authError != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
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
                    child: Text(_authError!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                  ),
                ],
              ),
            ),

          if (_isLoginMode) ...[
            // SIGN IN / LOGIN FORM
            Text(
              isBangla ? 'আপনার অ্যাকাউন্টে প্রবেশ করুন' : 'Sign In to Your Account',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _loginEmail,
              decoration: const InputDecoration(
                labelText: 'Gmail / Email Address',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              onChanged: (val) => _loginEmail = val,
            ),
            const SizedBox(height: 12),
            TextFormField(
              obscureText: _obscureLoginPassword,
              decoration: InputDecoration(
                labelText: isBangla ? 'পাসওয়ার্ড' : 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscureLoginPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obscureLoginPassword = !_obscureLoginPassword),
                ),
              ),
              onChanged: (val) => _loginPassword = val,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _showForgotPasswordDialog(context),
                child: Text(isBangla ? 'পাসওয়ার্ড ভুলে গেছেন?' : 'Forgot Password?'),
              ),
            ),
          ] else ...[
            // SIGN UP / REGISTRATION FORM
            Text(
              context.tr('select_account_type'),
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              context.isBangla
                  ? 'আপনার প্রয়োজন অনুযায়ী অ্যাকাউন্ট ধরন নির্বাচন করুন (শিক্ষার্থী বা শিক্ষক)।'
                  : 'Choose your account role (Student or Teacher). Admin roles are authorized separately.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            // Role Selection Cards (STUDENT or TEACHER only - Requirement 1C!)
            Row(
              children: [
                Expanded(
                  child: _buildRoleCard(
                    role: UserRole.student,
                    title: context.tr('role_student'),
                    subtitle: context.tr('student_desc'),
                    icon: Icons.school_outlined,
                    isSelected: _selectedRole == UserRole.student,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildRoleCard(
                    role: UserRole.teacher,
                    title: context.tr('role_teacher'),
                    subtitle: context.tr('teacher_desc'),
                    icon: Icons.psychology_outlined,
                    isSelected: _selectedRole == UserRole.teacher,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Role-specific Registration Form
            if (_selectedRole == UserRole.student) ...[
              Text(
                context.isBangla ? 'শিক্ষার্থীর তথ্য' : 'Student Academic Profile',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _studentName,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'নাম' : 'Full Name',
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                onChanged: (val) => _studentName = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _studentEmail,
                decoration: const InputDecoration(
                  labelText: 'Gmail Address (@gmail.com)',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                onChanged: (val) => _studentEmail = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                obscureText: _obscureSignupPassword,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)' : 'Create Password (min 6 chars)',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureSignupPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscureSignupPassword = !_obscureSignupPassword),
                  ),
                ),
                onChanged: (val) => _studentPassword = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _studentPreferredId,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: context.isBangla
                      ? 'পছন্দের স্টুডেন্ট আইডি (কমপক্ষে ৬ অক্ষর)'
                      : 'Preferred Student ID (min 6 chars)',
                  hintText: context.isBangla
                      ? 'যেমন: 23CSE008 বা 2201045'
                      : 'e.g. 23CSE008 or 2201045',
                  helperText: context.isBangla
                      ? 'শুধুমাত্র শিক্ষার্থীদের জন্য (কমপক্ষে ৬ অক্ষর ও সংখ্যা থাকতে হবে)'
                      : 'For Students only — minimum 6 characters (letters & digits)',
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                onChanged: (val) => _studentPreferredId = val,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _selectedLevel,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.isBangla ? 'একাডেমিক পর্যায়' : 'Academic Stage',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      items: [
                        'High School / College',
                        '1st Year CSE',
                        'Undergrad Year 2-3',
                        'Graduating Senior',
                        'Self-Learner / Career Switcher',
                      ]
                          .map((lvl) => DropdownMenuItem(
                                value: lvl,
                                child: Text(
                                  lvl,
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedLevel = val ?? _selectedLevel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      value: _selectedSemester,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.isBangla ? 'সেমিস্টার' : 'Semester',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      items: List.generate(8, (i) => i + 1)
                          .map((sem) => DropdownMenuItem(
                                value: sem,
                                child: Text(
                                  'Semester $sem',
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedSemester = val ?? _selectedSemester),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _studentInstitution,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'শিক্ষা প্রতিষ্ঠান / বিশ্ববিদ্যালয়' : 'University / College',
                  prefixIcon: const Icon(Icons.account_balance_outlined),
                ),
                onChanged: (val) => _studentInstitution = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _department,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'বিভাগ / প্রোগ্রাম' : 'Department / Program',
                  prefixIcon: const Icon(Icons.school),
                ),
                onChanged: (val) => _department = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _targetTrack,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'লক্ষ্য ক্যারিয়ার পদ' : 'Target Career Goal',
                  prefixIcon: const Icon(Icons.flag_outlined),
                ),
                onChanged: (val) => _targetTrack = val,
              ),
            ] else ...[
              Text(
                context.isBangla ? 'শিক্ষক প্রোফাইল তথ্য' : 'Faculty Profile Details',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _teacherName,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'শিক্ষকের নাম' : 'Professional Name',
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                onChanged: (val) => _teacherName = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _teacherEmail,
                decoration: const InputDecoration(
                  labelText: 'Gmail / Official Email',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
                onChanged: (val) => _teacherEmail = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                obscureText: _obscureSignupPassword,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)' : 'Create Password (min 6 chars)',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureSignupPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscureSignupPassword = !_obscureSignupPassword),
                  ),
                ),
                onChanged: (val) => _teacherPassword = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _designation,
                decoration: InputDecoration(
                  labelText: context.tr('verif_designation'),
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                onChanged: (val) => _designation = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _institution,
                decoration: InputDecoration(
                  labelText: context.tr('verif_inst_name'),
                  prefixIcon: const Icon(Icons.account_balance_outlined),
                ),
                onChanged: (val) => _institution = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _expertiseInput,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'সিএসই স্পেশালাইজেশন (কমা দিয়ে লিখুন)' : 'CSE Areas of Expertise',
                  prefixIcon: const Icon(Icons.bolt_outlined),
                ),
                onChanged: (val) => _expertiseInput = val,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _bio,
                decoration: InputDecoration(
                  labelText: context.isBangla ? 'শিক্ষক পরিচিতি / বায়ো' : 'Professional Biography',
                  prefixIcon: const Icon(Icons.notes_outlined),
                ),
                onChanged: (val) => _bio = val,
              ),
            ],
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildRoleCard({
    required UserRole role,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => setState(() => _selectedRole = role),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryLight.withOpacity(0.12)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primaryLight : Theme.of(context).dividerColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: isSelected ? AppColors.primaryLight : Theme.of(context).disabledColor,
                  size: 24,
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: AppColors.primaryLight, size: 18),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isSelected ? AppColors.primaryLight : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).textTheme.bodySmall?.color,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
