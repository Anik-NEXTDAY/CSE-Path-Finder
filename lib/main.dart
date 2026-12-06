import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'data/services/storage_service.dart';
import 'data/services/supabase_auth_service.dart';
import 'providers/app_state_provider.dart';
import 'providers/user_profile_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/roadmap_provider.dart';
import 'providers/account_provider.dart';
import 'providers/assignment_provider.dart';
import 'providers/document_provider.dart';
import 'ui/screens/splash_onboarding_screen.dart';
import 'ui/screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase (real backend)
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  await StorageService.init();
  final hasOnboarded = await StorageService.getHasOnboarded();
  final hasActiveSession = Supabase.instance.client.auth.currentSession != null;

  runApp(
    CSEPathfinderApp(
      hasOnboarded: hasOnboarded && hasActiveSession,
      startAtLogin: hasOnboarded && !hasActiveSession,
    ),
  );
}

class CSEPathfinderApp extends StatelessWidget {
  final bool hasOnboarded;
  final bool startAtLogin;

  const CSEPathfinderApp({
    super.key,
    required this.hasOnboarded,
    this.startAtLogin = false,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider(create: (_) => AccountProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => RoadmapProvider()),
        ChangeNotifierProvider(create: (_) => AssignmentProvider()),
        ChangeNotifierProvider(create: (_) => DocumentProvider()),
      ],
      child: Consumer2<AppStateProvider, AccountProvider>(
        builder: (context, appState, accountProvider, _) {
          Widget homeScreen;
          if (SupabaseAuthService.isInitialized) {
            final hasSession = Supabase.instance.client.auth.currentSession != null;
            final isAuthenticated = hasSession || accountProvider.currentUser != null;
            if (isAuthenticated && (hasOnboarded || hasSession)) {
              homeScreen = const MainNavigationScreen();
            } else {
              homeScreen = SplashOnboardingScreen(
                initialPage: startAtLogin ? 3 : 0,
                initialLoginMode: startAtLogin,
              );
            }
          } else {
            homeScreen = hasOnboarded
                ? const MainNavigationScreen()
                : SplashOnboardingScreen(
                    initialPage: startAtLogin ? 3 : 0,
                    initialLoginMode: startAtLogin,
                  );
          }

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: homeScreen,
          );
        },
      ),
    );
  }
}
