import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/data/models/app_notification.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
import 'package:cse_pathfinder/data/services/supabase_auth_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';

class AssignmentProvider extends ChangeNotifier {
  List<AssignmentModel> _assignments = [];
  bool _isLoading = true;

  List<AssignmentModel> get assignments => _assignments;
  bool get isLoading => _isLoading;

  AssignmentProvider() {
    _load();
    if (SupabaseAuthService.isInitialized) {
      SupabaseAuthService.authStateChanges.listen((data) {
        if (data.session != null) {
          syncFromSupabase();
        }
      });
    }
  }

  Future<void> _load() async {
    _assignments = await StorageService.loadAssignments();
    if (SupabaseAuthService.isInitialized &&
        Supabase.instance.client.auth.currentUser != null) {
      await syncFromSupabase();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> syncFromSupabase() async {
    if (!SupabaseAuthService.isInitialized) return;
    if (Supabase.instance.client.auth.currentUser == null) return;
    try {
      final rows = await Supabase.instance.client
          .from('assignments')
          .select()
          .order('created_at', ascending: false);

      final rawRows = List<Map<String, dynamic>>.from(rows);
      final Map<String, Map<String, dynamic>> profileByStudentId = {};
      final Map<String, Map<String, dynamic>> profileByTeacherId = {};
      try {
        final profileRows = await Supabase.instance.client
            .from('profiles')
            .select('student_id, teacher_id, name, institution, department, academic_level, official_email');
        for (final p in List<Map<String, dynamic>>.from(profileRows)) {
          final stuId = p['student_id']?.toString().trim().toUpperCase() ?? '';
          final teaId = p['teacher_id']?.toString().trim().toUpperCase() ?? '';
          if (stuId.isNotEmpty) profileByStudentId[stuId] = p;
          if (teaId.isNotEmpty) profileByTeacherId[teaId] = p;
        }
      } catch (_) {}

      final localById = {for (final a in _assignments) a.id: a};
      final synced = <AssignmentModel>[];

      for (final r in rawRows) {
        final id = r['id']?.toString() ?? '';
        final cached = localById[id];
        final rawStatus = r['status']?.toString() ?? 'draft';
        final parsedStatus = AssignmentStatus.values.firstWhere(
          (s) => s.name == rawStatus,
          orElse: () => cached?.status ?? AssignmentStatus.draft,
        );

        final stuId = r['student_id']?.toString() ?? cached?.studentId ?? '';
        final teaId = r['teacher_id']?.toString() ?? cached?.teacherId;
        final stuProf = profileByStudentId[stuId.trim().toUpperCase()];
        final teaProf = teaId != null
            ? profileByTeacherId[teaId.trim().toUpperCase()]
            : null;

        final stuEmail = stuProf?['official_email']?.toString().trim() ?? '';
        final teaEmail = teaProf?['official_email']?.toString().trim() ?? '';
        final resolvedStudentName = AccountProvider.safeDisplayName(
          stuProf?['name']?.toString(),
          email: stuEmail,
          fallback: AccountProvider.safeDisplayName(
            cached?.studentName,
            fallback: 'Student',
          ),
        );
        final resolvedTeacherName = (teaId == null || teaId.isEmpty)
            ? null
            : AccountProvider.safeDisplayName(
                teaProf?['name']?.toString(),
                email: teaEmail,
                fallback: AccountProvider.safeDisplayName(
                  cached?.teacherName,
                  fallback: 'Faculty Member',
                ),
              );

        synced.add(
          AssignmentModel(
            id: id,
            studentId: stuId,
            studentName: resolvedStudentName,
            studentAcademicLevel: (stuProf?['academic_level']?.toString().trim().isNotEmpty ?? false)
                ? stuProf!['academic_level'].toString().trim()
                : (cached?.studentAcademicLevel ?? '1st Year CSE'),
            semester: (r['semester'] is int) ? r['semester'] as int : (cached?.semester ?? 1),
            institution: (stuProf?['institution']?.toString().trim().isNotEmpty ?? false)
                ? stuProf!['institution'].toString().trim()
                : (cached?.institution ?? 'Department of CSE'),
            department: (stuProf?['department']?.toString().trim().isNotEmpty ?? false)
                ? stuProf!['department'].toString().trim()
                : (cached?.department ?? 'Computer Science & Engineering'),
            academicYear: cached?.academicYear ?? '2025-2026',
            assignmentCategory: cached?.assignmentCategory ?? r['selected_field']?.toString() ?? 'Software Engineering',
            teacherId: teaId,
            teacherName: resolvedTeacherName,
            title: r['title']?.toString() ?? cached?.title ?? '',
            templateType: cached?.templateType ?? 'Custom Assignment',
            selectedField: r['selected_field']?.toString() ?? cached?.selectedField ?? 'Software Engineering',
            selectedCareerRole: r['selected_career_role']?.toString() ?? cached?.selectedCareerRole ?? 'Software Engineer',
            whySelected: cached?.whySelected ?? '',
            learnedSoFar: cached?.learnedSoFar ?? '',
            personalInterests: cached?.personalInterests ?? '',
            questionsDifficulties: cached?.questionsDifficulties ?? '',
            description: r['description']?.toString() ?? cached?.description ?? '',
            attachments: r['attachments'] is List
                ? List<String>.from(r['attachments'])
                : (cached?.attachments ?? []),
            links: r['links'] is List
                ? List<String>.from(r['links'])
                : (cached?.links ?? []),
            status: parsedStatus,
            grade: r['grade']?.toString() ?? cached?.grade,
            createdAt: r['created_at'] != null
                ? DateTime.tryParse(r['created_at'].toString()) ?? DateTime.now()
                : DateTime.now(),
            submittedAt: r['submitted_at'] != null
                ? DateTime.tryParse(r['submitted_at'].toString())
                : cached?.submittedAt,
            updatedAt: r['updated_at'] != null
                ? DateTime.tryParse(r['updated_at'].toString()) ?? DateTime.now()
                : DateTime.now(),
            feedbackHistory: cached?.feedbackHistory ?? [],
          ),
        );
      }

      _assignments = synced;
      await StorageService.saveAssignments(_assignments);
      notifyListeners();
    } catch (e) {
      debugPrint('AssignmentProvider syncFromSupabase error: $e');
    }
  }

  Future<void> _upsertAssignmentToSupabase(AssignmentModel a) async {
    if (!SupabaseAuthService.isInitialized) return;
    final supaUser = Supabase.instance.client.auth.currentUser;
    if (supaUser == null) return;

    String? teacherUserId;
    if (a.teacherId != null && a.teacherId!.isNotEmpty) {
      try {
        final tProfile = await Supabase.instance.client
            .from('profiles')
            .select('id')
            .ilike('teacher_id', a.teacherId!)
            .maybeSingle();
        teacherUserId = tProfile?['id']?.toString();
      } catch (_) {}
    }

    final dbStatus = a.status == AssignmentStatus.revisionRequested
        ? 'reviewed'
        : a.status.name;

    final payload = <String, dynamic>{
      'id': a.id,
      'student_id': a.studentId,
      'student_user_id': supaUser.id,
      'teacher_id': a.teacherId,
      'teacher_user_id': ?teacherUserId,
      'title': a.title,
      'status': dbStatus,
      'selected_field': a.selectedField,
      'selected_career_role': a.selectedCareerRole,
      'description': a.description,
      'semester': a.semester,
      'grade': a.grade,
      'feedback': a.feedbackHistory.isNotEmpty ? a.feedbackHistory.last.feedbackText : null,
      'attachments': a.attachments,
      'links': a.links,
      'submitted_at': a.submittedAt?.toIso8601String(),
      'reviewed_at': a.feedbackHistory.isNotEmpty ? a.feedbackHistory.last.createdAt.toIso8601String() : null,
      'created_at': a.createdAt.toIso8601String(),
      'updated_at': a.updatedAt.toIso8601String(),
    };

    try {
      await Supabase.instance.client.from('assignments').upsert(payload);
    } catch (e) {
      debugPrint('Supabase upsert assignment error: $e');
    }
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

    final safeStuName = AccountProvider.safeDisplayName(studentName, fallback: 'Student');
    final safeTeaName = (teacherName == null || teacherName.trim().isEmpty)
        ? null
        : AccountProvider.safeDisplayName(teacherName, fallback: 'Faculty Member');

    final assignment = AssignmentModel(
      id: newId,
      studentId: studentId,
      studentName: safeStuName,
      studentAcademicLevel: studentAcademicLevel,
      semester: semester,
      institution: institution,
      department: department,
      academicYear: academicYear,
      assignmentCategory: assignmentCategory ?? selectedField,
      teacherId: teacherId,
      teacherName: safeTeaName,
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
    await _upsertAssignmentToSupabase(assignment);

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
      await _upsertAssignmentToSupabase(assignment);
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
    await _upsertAssignmentToSupabase(asn);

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
    await _upsertAssignmentToSupabase(asn);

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
      await _upsertAssignmentToSupabase(_assignments[idx]);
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
    await _upsertAssignmentToSupabase(asn);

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
    if (SupabaseAuthService.isInitialized &&
        Supabase.instance.client.auth.currentUser != null) {
      try {
        await Supabase.instance.client
            .from('assignments')
            .delete()
            .eq('id', assignmentId);
      } catch (e) {
        debugPrint('Supabase delete assignment error: $e');
      }
    }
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
