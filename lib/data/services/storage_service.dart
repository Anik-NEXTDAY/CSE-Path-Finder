import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cse_pathfinder/core/constants/app_constants.dart';
import 'package:cse_pathfinder/data/models/user_profile.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/teacher_connection.dart';
import 'package:cse_pathfinder/data/models/teacher_verification.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/data/models/app_notification.dart';
import 'package:cse_pathfinder/data/models/document_model.dart';
import 'package:cse_pathfinder/data/models/audit_log.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Clears all cached local account/session data on logout or when no Supabase session exists.
  static Future<void> clearAccountCache() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyActiveAccount);
    await prefs.remove(AppConstants.keyUserAccounts);
    await prefs.remove(AppConstants.keyUserProfile);
    await prefs.setBool(AppConstants.keyHasOnboarded, false);
  }

  // User Profile
  static Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(profile.toJson());
    await prefs.setString(AppConstants.keyUserProfile, jsonStr);
  }

  static Future<UserProfile> loadUserProfile() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyUserProfile);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final Map<String, dynamic> map = jsonDecode(jsonStr);
        return UserProfile.fromJson(map);
      } catch (e) {
        return UserProfile.defaultProfile();
      }
    }
    return UserProfile.defaultProfile();
  }

  // Dark Mode
  static Future<void> saveThemeMode(bool isDark) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsDarkMode, isDark);
  }

  static Future<bool> loadThemeMode() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsDarkMode) ?? true; // Default dark
  }

  // Onboarded state
  static Future<void> setHasOnboarded(bool value) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyHasOnboarded, value);
  }

  static Future<bool> getHasOnboarded() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyHasOnboarded) ?? false;
  }

  // Language Preference
  static Future<void> saveLanguage(String langCode) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyLanguage, langCode);
  }

  static Future<String> loadLanguage() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyLanguage) ?? 'en'; // Default English
  }

  // Active User Account (returns null if unauthenticated / not cached)
  static Future<void> saveActiveAccount(UserAccount? account) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    if (account == null) {
      await prefs.remove(AppConstants.keyActiveAccount);
      return;
    }
    final jsonStr = jsonEncode(account.toJson());
    await prefs.setString(AppConstants.keyActiveAccount, jsonStr);
  }

  static Future<UserAccount?> loadActiveAccount() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyActiveAccount);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        return UserAccount.fromJson(jsonDecode(jsonStr));
      } catch (_) {}
    }
    return null;
  }

  // User Accounts
  static Future<void> saveUserAccounts(List<UserAccount> accounts) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final list = accounts.map((a) => a.toJson()).toList();
    await prefs.setString(AppConstants.keyUserAccounts, jsonEncode(list));
  }

  static Future<List<UserAccount>> loadUserAccounts() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyUserAccounts);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(jsonStr);
        return list.map((item) => UserAccount.fromJson(item as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    return [];
  }

  // Teacher Connections
  static Future<void> saveTeacherConnections(List<TeacherConnection> conns) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final list = conns.map((c) => c.toJson()).toList();
    await prefs.setString(AppConstants.keyTeacherConnections, jsonEncode(list));
  }

  static Future<List<TeacherConnection>> loadTeacherConnections() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyTeacherConnections);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(jsonStr);
        return list.map((c) => TeacherConnection.fromJson(c as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    return [];
  }

  // Verification Applications
  static Future<void> saveVerificationApplications(List<TeacherVerificationApplication> apps) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final list = apps.map((a) => a.toJson()).toList();
    await prefs.setString(AppConstants.keyVerificationApplications, jsonEncode(list));
  }

  static Future<List<TeacherVerificationApplication>> loadVerificationApplications() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyVerificationApplications);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(jsonStr);
        return list
            .map((a) => TeacherVerificationApplication.fromJson(a as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    return [];
  }

  // Assignments
  static Future<void> saveAssignments(List<AssignmentModel> assignments) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final list = assignments.map((a) => a.toJson()).toList();
    await prefs.setString(AppConstants.keyAssignments, jsonEncode(list));
  }

  static Future<List<AssignmentModel>> loadAssignments() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyAssignments);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(jsonStr);
        return list.map((a) => AssignmentModel.fromJson(a as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    return [];
  }

  // Notifications
  static Future<void> saveNotifications(List<AppNotification> notifs) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final list = notifs.map((n) => n.toJson()).toList();
    await prefs.setString(AppConstants.keyNotifications, jsonEncode(list));
  }

  static Future<List<AppNotification>> loadNotifications() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyNotifications);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(jsonStr);
        return list.map((n) => AppNotification.fromJson(n as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    return [];
  }

  // Documents
  static Future<void> saveDocuments(List<DocumentModel> docs) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final list = docs.map((d) => d.toJson()).toList();
    await prefs.setString(AppConstants.keyDocuments, jsonEncode(list));
  }

  static Future<List<DocumentModel>> loadDocuments() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyDocuments);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(jsonStr);
        return list.map((d) => DocumentModel.fromJson(d as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    return [];
  }

  // Audit Logs
  static Future<void> saveAuditLogs(List<AuditLogEntry> logs) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final list = logs.map((l) => l.toJson()).toList();
    await prefs.setString(AppConstants.keyAuditLogs, jsonEncode(list));
  }

  static Future<List<AuditLogEntry>> loadAuditLogs() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyAuditLogs);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(jsonStr);
        return list.map((l) => AuditLogEntry.fromJson(l as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    return [];
  }
}
