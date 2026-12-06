import 'package:flutter/material.dart';
import '../data/models/roadmap_item.dart';
import '../data/repositories/roadmaps_data.dart';

class RoadmapProvider extends ChangeNotifier {
  late PersonalizedRoadmap _currentRoadmap;
  String _selectedTrack = 'Cybersecurity Analyst';
  String _academicLevel = '1st Year CSE';
  int _startingSemester = 1;
  int _weeklyHours = 18;
  final Set<String> _completedMilestoneIds = {};

  PersonalizedRoadmap get currentRoadmap => _currentRoadmap;
  String get selectedTrack => _selectedTrack;
  String get academicLevel => _academicLevel;
  int get startingSemester => _startingSemester;
  int get weeklyHours => _weeklyHours;
  Set<String> get completedMilestoneIds => _completedMilestoneIds;

  RoadmapProvider() {
    _generateRoadmap();
  }

  void updateParameters({
    String? track,
    String? academicLevel,
    int? startingSemester,
    int? weeklyHours,
  }) {
    if (track != null) _selectedTrack = track;
    if (academicLevel != null) _academicLevel = academicLevel;
    if (startingSemester != null) _startingSemester = startingSemester;
    if (weeklyHours != null) _weeklyHours = weeklyHours;

    _generateRoadmap();
    notifyListeners();
  }

  void _generateRoadmap() {
    _currentRoadmap = RoadmapsData.getRoadmapForTrack(
      track: _selectedTrack,
      academicLevel: _academicLevel,
      startingSemester: _startingSemester,
      weeklyHours: _weeklyHours,
    );
  }

  void toggleMilestone(String milestoneId) {
    if (_completedMilestoneIds.contains(milestoneId)) {
      _completedMilestoneIds.remove(milestoneId);
    } else {
      _completedMilestoneIds.add(milestoneId);
    }
    notifyListeners();
  }

  bool isMilestoneCompleted(String milestoneId) {
    return _completedMilestoneIds.contains(milestoneId);
  }

  double calculateProgressPercentage() {
    int totalMilestones = 0;
    for (var sem in _currentRoadmap.semesters) {
      totalMilestones += sem.universityCurriculum.length;
      totalMilestones += sem.industryPracticalSkills.length;
    }
    if (totalMilestones == 0) return 0.0;
    return (_completedMilestoneIds.length / totalMilestones).clamp(0.0, 1.0);
  }
}
