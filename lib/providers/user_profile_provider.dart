import 'package:flutter/material.dart';
import '../data/models/user_profile.dart';
import '../data/services/storage_service.dart';

class UserProfileProvider extends ChangeNotifier {
  UserProfile _profile = UserProfile.defaultProfile();
  bool _isLoading = true;

  UserProfile get profile => _profile;
  bool get isLoading => _isLoading;

  UserProfileProvider() {
    _load();
  }

  Future<void> _load() async {
    _profile = await StorageService.loadUserProfile();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? academicLevel,
    int? semester,
    String? targetCareerRole,
    int? weeklyStudyHours,
  }) async {
    if (name != null) _profile.name = name;
    if (email != null) _profile.email = email;
    if (academicLevel != null) _profile.academicLevel = academicLevel;
    if (semester != null) _profile.semester = semester;
    if (targetCareerRole != null) _profile.targetCareerRole = targetCareerRole;
    if (weeklyStudyHours != null) _profile.weeklyStudyHours = weeklyStudyHours;

    await StorageService.saveUserProfile(_profile);
    notifyListeners();
  }

  Future<void> markChallengeCompleted(String challengeId) async {
    _profile.completedChallengeIds.add(challengeId);
    await StorageService.saveUserProfile(_profile);
    notifyListeners();
  }

  Future<void> addProject(UserProjectRecord project) async {
    _profile.loggedProjects.add(project);
    await StorageService.saveUserProfile(_profile);
    notifyListeners();
  }

  Future<void> setSkillProficiency(String skillName, String proficiencyLabel) async {
    _profile.skillProficiencies[skillName] = proficiencyLabel;
    await StorageService.saveUserProfile(_profile);
    notifyListeners();
  }
}
