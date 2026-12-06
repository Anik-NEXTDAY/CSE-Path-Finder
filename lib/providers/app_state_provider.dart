import 'package:flutter/material.dart';
import '../data/services/storage_service.dart';

class AppStateProvider extends ChangeNotifier {
  bool _isDarkMode = true;
  String _languageCode = 'en';
  int _currentTabIndex = 0;
  String _searchQuery = '';
  Set<String> _bookmarkedRoles = {};
  Set<String> _bookmarkedScholarships = {};
  Set<String> _bookmarkedGovFacilities = {};

  bool get isDarkMode => _isDarkMode;
  String get languageCode => _languageCode;
  bool get isBangla => _languageCode == 'bn';
  int get currentTabIndex => _currentTabIndex;
  String get searchQuery => _searchQuery;
  Set<String> get bookmarkedRoles => _bookmarkedRoles;
  Set<String> get bookmarkedScholarships => _bookmarkedScholarships;
  Set<String> get bookmarkedGovFacilities => _bookmarkedGovFacilities;

  AppStateProvider() {
    _init();
  }

  Future<void> _init() async {
    _isDarkMode = await StorageService.loadThemeMode();
    _languageCode = await StorageService.loadLanguage();
    final profile = await StorageService.loadUserProfile();
    _bookmarkedRoles = profile.bookmarkedRoleIds;
    _bookmarkedScholarships = profile.bookmarkedScholarshipIds;
    _bookmarkedGovFacilities = profile.bookmarkedGovFacilityIds;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    StorageService.saveThemeMode(_isDarkMode);
    notifyListeners();
  }

  void setLanguage(String code) {
    if (_languageCode != code) {
      _languageCode = code;
      StorageService.saveLanguage(code);
      notifyListeners();
    }
  }

  void toggleLanguage() {
    final next = _languageCode == 'bn' ? 'en' : 'bn';
    setLanguage(next);
  }

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleBookmarkRole(String roleId) {
    if (_bookmarkedRoles.contains(roleId)) {
      _bookmarkedRoles.remove(roleId);
    } else {
      _bookmarkedRoles.add(roleId);
    }
    _persistBookmarks();
    notifyListeners();
  }

  void toggleBookmarkScholarship(String scholarshipId) {
    if (_bookmarkedScholarships.contains(scholarshipId)) {
      _bookmarkedScholarships.remove(scholarshipId);
    } else {
      _bookmarkedScholarships.add(scholarshipId);
    }
    _persistBookmarks();
    notifyListeners();
  }

  void toggleBookmarkGov(String govId) {
    if (_bookmarkedGovFacilities.contains(govId)) {
      _bookmarkedGovFacilities.remove(govId);
    } else {
      _bookmarkedGovFacilities.add(govId);
    }
    _persistBookmarks();
    notifyListeners();
  }

  Future<void> _persistBookmarks() async {
    final profile = await StorageService.loadUserProfile();
    profile.bookmarkedRoleIds = _bookmarkedRoles;
    profile.bookmarkedScholarshipIds = _bookmarkedScholarships;
    profile.bookmarkedGovFacilityIds = _bookmarkedGovFacilities;
    await StorageService.saveUserProfile(profile);
  }
}
