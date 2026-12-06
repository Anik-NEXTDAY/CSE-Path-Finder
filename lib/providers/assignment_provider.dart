import 'package:flutter/material.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/data/models/app_notification.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';

class AssignmentProvider extends ChangeNotifier {
  List<AssignmentModel> _assignments = [];
  bool _isLoading = true;

  List<AssignmentModel> get assignments => _assignments;
  bool get isLoading => _isLoading;

  AssignmentProvider() {
    _load();
  }

  Future<void> _load() async {
    _assignments = await StorageService.loadAssignments();
    _isLoading = false;
    notifyListeners();
  }

  // Create Assignment (as draft or submitted) with Semester & Academic Details
  Future<AssignmentModel> createAssignment({
    required String studentId,
    required String studentName,
    required String studentAcademicLevel,
    int semester = 1,
    String institution = 'Department of CSE',
    String department = 'Computer Science & Engineering',
    String academicYear = '2025-2026',
    String? assignmentCategory,
    String? teacherId,
    String? teacherName,
    required String title,
    required String templateType,
    required String selectedField,
    required String selectedCareerRole,
    required String whySelected,
    required String learnedSoFar,
    required String personalInterests,
    required String questionsDifficulties,
    required String description,
    List<String>? attachments,
    List<String>? links,
    bool isDraft = false,
    AccountProvider? accountProvider,
  }) async {
    final now = DateTime.now();
    final newId = 'ASN-${now.year}-${(now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}';

    final assignment = AssignmentModel(
      id: newId,
      studentId: studentId,
      studentName: studentName,
      studentAcademicLevel: studentAcademicLevel,
      semester: semester,
      institution: institution,
      department: department,
      academicYear: academicYear,
      assignmentCategory: assignmentCategory ?? selectedField,
      teacherId: teacherId,
      teacherName: teacherName,
      title: title,
      templateType: templateType,
      selectedField: selectedField,
      selectedCareerRole: selectedCareerRole,
      whySelected: whySelected,
      learnedSoFar: learnedSoFar,
      personalInterests: personalInterests,
      questionsDifficulties: questionsDifficulties,
      description: description,
      attachments: attachments ?? [],
      links: links ?? [],
      status: isDraft ? AssignmentStatus.draft : AssignmentStatus.submitted,
      createdAt: now,
      submittedAt: isDraft ? null : now,
      updatedAt: now,
    );

    _assignments.insert(0, assignment);
    await StorageService.saveAssignments(_assignments);

    if (!isDraft && teacherId != null && accountProvider != null) {
      await accountProvider.addNotification(
        recipientId: teacherId,
        title: 'New Student Assignment Submitted',
        message: '$studentName ($studentId, Sem $semester) submitted: "$title"',
        type: NotificationType.assignmentSubmitted,
        targetId: assignment.id,
      );

      await accountProvider.addAuditLog(
        action: 'ASSIGNMENT_SUBMITTED',
        details: '$studentName ($studentId) submitted $newId to $teacherName (Sem $semester)',
        targetId: assignment.id,
        targetName: assignment.title,
      );
    }

    notifyListeners();
    return assignment;
  }

  // Update existing Assignment
  Future<void> updateAssignment(AssignmentModel assignment) async {
    final idx = _assignments.indexWhere((a) => a.id == assignment.id);
    if (idx != -1) {
      assignment.updatedAt = DateTime.now();
      _assignments[idx] = assignment;
      await StorageService.saveAssignments(_assignments);
      notifyListeners();
    }
  }

  // Submit a Draft Assignment
  Future<void> submitDraftAssignment({
    required String assignmentId,
    required String teacherId,
    required String teacherName,
    AccountProvider? accountProvider,
  }) async {
    final idx = _assignments.indexWhere((a) => a.id == assignmentId);
    if (idx == -1) return;

    final asn = _assignments[idx];
    asn.teacherId = teacherId;
    asn.teacherName = teacherName;
    asn.status = AssignmentStatus.submitted;
    asn.submittedAt = DateTime.now();
    asn.updatedAt = DateTime.now();

    await StorageService.saveAssignments(_assignments);

    if (accountProvider != null) {
      await accountProvider.addNotification(
        recipientId: teacherId,
        title: 'New Student Assignment Submitted',
        message: '${asn.studentName} (${asn.studentId}, Sem ${asn.semester}) submitted: "${asn.title}"',
        type: NotificationType.assignmentSubmitted,
        targetId: asn.id,
      );

      await accountProvider.addAuditLog(
        action: 'ASSIGNMENT_SUBMITTED',
        details: '${asn.studentName} submitted draft ${asn.id} to $teacherName',
        targetId: asn.id,
        targetName: asn.title,
      );
    }

    notifyListeners();
  }

  // Resubmit Assignment after revision
  Future<void> resubmitAssignment({
    required String assignmentId,
    required String updatedDescription,
    required String updatedQuestions,
    List<String>? newAttachments,
    List<String>? newLinks,
    AccountProvider? accountProvider,
  }) async {
    final idx = _assignments.indexWhere((a) => a.id == assignmentId);
    if (idx == -1) return;

    final asn = _assignments[idx];
    asn.description = updatedDescription;
    asn.questionsDifficulties = updatedQuestions;
    if (newAttachments != null) asn.attachments = newAttachments;
    if (newLinks != null) asn.links = newLinks;
    asn.status = AssignmentStatus.submitted;
    asn.updatedAt = DateTime.now();

    await StorageService.saveAssignments(_assignments);

    if (asn.teacherId != null && accountProvider != null) {
      await accountProvider.addNotification(
        recipientId: asn.teacherId!,
        title: 'Revised Assignment Submitted',
        message: '${asn.studentName} has revised and resubmitted: "${asn.title}"',
        type: NotificationType.assignmentSubmitted,
        targetId: asn.id,
      );
    }

    notifyListeners();
  }

  // Teacher: Update Assignment Status (e.g. Under Review)
  Future<void> setAssignmentStatus(String assignmentId, AssignmentStatus status) async {
    final idx = _assignments.indexWhere((a) => a.id == assignmentId);
    if (idx != -1) {
      _assignments[idx].status = status;
      _assignments[idx].updatedAt = DateTime.now();
      await StorageService.saveAssignments(_assignments);
      notifyListeners();
    }
  }

  // Teacher: Provide Feedback
  Future<void> addTeacherFeedback({
    required String assignmentId,
    required String teacherId,
    required String teacherName,
    required String feedbackText,
    List<String>? recommendedResources,
    List<String>? suggestedSkills,
    List<String>? suggestedProjects,
    String careerGuidance = '',
    String? revisionNotes,
    String? grade,
    required AssignmentStatus nextStatus,
    AccountProvider? accountProvider,
  }) async {
    final idx = _assignments.indexWhere((a) => a.id == assignmentId);
    if (idx == -1) return;

    final asn = _assignments[idx];
    final feedback = AssignmentFeedback(
      id: 'fb_${DateTime.now().millisecondsSinceEpoch}',
      teacherId: teacherId,
      teacherName: teacherName,
      feedbackText: feedbackText,
      recommendedResources: recommendedResources,
      suggestedSkills: suggestedSkills,
      suggestedProjects: suggestedProjects,
      careerGuidance: careerGuidance,
      revisionNotes: revisionNotes,
      grade: grade,
      createdAt: DateTime.now(),
    );

    asn.feedbackHistory.add(feedback);
    asn.status = nextStatus;
    if (grade != null && grade.isNotEmpty) {
      asn.grade = grade;
    }
    asn.updatedAt = DateTime.now();

    await StorageService.saveAssignments(_assignments);

    if (accountProvider != null) {
      final isRevision = nextStatus == AssignmentStatus.revisionRequested;
      await accountProvider.addNotification(
        recipientId: asn.studentId,
        title: isRevision ? 'Revision Requested on Assignment' : 'Teacher Feedback Available',
        message: isRevision
            ? '$teacherName has requested revisions on "${asn.title}". Please review requirements.'
            : '$teacherName provided comprehensive feedback on "${asn.title}".',
        type: isRevision ? NotificationType.revisionRequested : NotificationType.feedbackReceived,
        targetId: asn.id,
      );

      await accountProvider.addAuditLog(
        action: 'FEEDBACK_PROVIDED',
        details: '$teacherName provided feedback for ${asn.studentName} on ${asn.id}',
        targetId: asn.id,
        targetName: asn.title,
      );
    }

    notifyListeners();
  }

  // Delete Draft
  Future<void> deleteAssignment(String assignmentId) async {
    _assignments.removeWhere((a) => a.id == assignmentId);
    await StorageService.saveAssignments(_assignments);
    notifyListeners();
  }

  // Student Filter Queries with Semester Support (Requirement 7)
  List<AssignmentModel> getAssignmentsForStudent(String studentId, {int? semester, AssignmentStatus? status}) {
    return _assignments.where((a) {
      if (a.studentId != studentId) return false;
      if (semester != null && a.semester != semester) return false;
      if (status != null && a.status != status) return false;
      return true;
    }).toList();
  }

  List<int> getAvailableSemestersForStudent(String studentId) {
    final studentAsns = _assignments.where((a) => a.studentId == studentId);
    final sems = studentAsns.map((a) => a.semester).toSet().toList();
    sems.sort();
    return sems;
  }

  // Teacher Filter Queries with Multi-Dimensional Filtering (Requirement 7)
  List<AssignmentModel> getAssignmentsForTeacher(
    String teacherId, {
    int? semester,
    String? institution,
    String? department,
    String? studentId,
    AssignmentStatus? status,
    String? category,
  }) {
    return _assignments.where((a) {
      final matchesTeacher = a.teacherId?.toUpperCase() == teacherId.toUpperCase();
      if (!matchesTeacher) return false;
      if (semester != null && a.semester != semester) return false;
      if (institution != null && institution.isNotEmpty && a.institution != institution) return false;
      if (department != null && department.isNotEmpty && a.department != department) return false;
      if (studentId != null && studentId.isNotEmpty && a.studentId != studentId) return false;
      if (status != null && a.status != status) return false;
      if (category != null && category.isNotEmpty && a.assignmentCategory != category) return false;
      return true;
    }).toList();
  }

  List<int> getAvailableSemestersForTeacher(String teacherId) {
    final teacherAsns = _assignments.where((a) => a.teacherId?.toUpperCase() == teacherId.toUpperCase());
    final sems = teacherAsns.map((a) => a.semester).toSet().toList();
    sems.sort();
    return sems;
  }

  List<String> getAvailableInstitutionsForTeacher(String teacherId) {
    final teacherAsns = _assignments.where((a) => a.teacherId?.toUpperCase() == teacherId.toUpperCase());
    final insts = teacherAsns.map((a) => a.institution).where((i) => i.isNotEmpty).toSet().toList();
    insts.sort();
    return insts;
  }

  List<String> getAvailableDepartmentsForTeacher(String teacherId) {
    final teacherAsns = _assignments.where((a) => a.teacherId?.toUpperCase() == teacherId.toUpperCase());
    final depts = teacherAsns.map((a) => a.department).where((d) => d.isNotEmpty).toSet().toList();
    depts.sort();
    return depts;
  }

  // Admin Global Assignment Oversight
  List<AssignmentModel> getAllAssignmentsForAdmin({
    int? semester,
    String? institution,
    String? department,
    AssignmentStatus? status,
  }) {
    return _assignments.where((a) {
      if (semester != null && a.semester != semester) return false;
      if (institution != null && institution.isNotEmpty && a.institution != institution) return false;
      if (department != null && department.isNotEmpty && a.department != department) return false;
      if (status != null && a.status != status) return false;
      return true;
    }).toList();
  }
}
