import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cse_pathfinder/core/constants/app_constants.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/data/repositories/assignment_templates_data.dart';
import 'package:cse_pathfinder/data/services/supabase_auth_service.dart';
import 'package:cse_pathfinder/data/services/supabase_storage_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'package:cse_pathfinder/ui/screens/teachers/student_teachers_screen.dart';

class CreateAssignmentScreen extends StatefulWidget {
  final AssignmentModel? initialDraft;

  const CreateAssignmentScreen({super.key, this.initialDraft});

  @override
  State<CreateAssignmentScreen> createState() => _CreateAssignmentScreenState();
}

class _CreateAssignmentScreenState extends State<CreateAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();

  String _templateType = 'Custom Assignment';
  late TextEditingController _titleController;
  late TextEditingController _fieldController;
  late TextEditingController _roleController;
  late TextEditingController _whySelectedController;
  late TextEditingController _learnedSoFarController;
  late TextEditingController _personalInterestsController;
  late TextEditingController _questionsController;
  late TextEditingController _descriptionController;
  late TextEditingController _newAttachmentController;
  late TextEditingController _newLinkController;

  // Academic Information Fields
  late int _selectedSemester;
  late String _institution;
  late String _department;
  late String _academicYear;

  List<String> _attachments = [];
  List<String> _links = [];
  String? _selectedTeacherId;
  String? _selectedTeacherName;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    _templateType = draft?.templateType ?? 'Custom Assignment';
    _titleController = TextEditingController(text: draft?.title ?? '');
    _fieldController = TextEditingController(text: draft?.selectedField ?? AppConstants.fieldCategories[1]);
    _roleController = TextEditingController(text: draft?.selectedCareerRole ?? 'Software Engineer');
    _whySelectedController = TextEditingController(text: draft?.whySelected ?? '');
    _learnedSoFarController = TextEditingController(text: draft?.learnedSoFar ?? '');
    _personalInterestsController = TextEditingController(text: draft?.personalInterests ?? '');
    _questionsController = TextEditingController(text: draft?.questionsDifficulties ?? '');
    _descriptionController = TextEditingController(text: draft?.description ?? '');
    _newAttachmentController = TextEditingController();
    _newLinkController = TextEditingController();

    if (draft != null) {
      _attachments = List.from(draft.attachments);
      _links = List.from(draft.links);
      _selectedTeacherId = draft.teacherId;
      _selectedTeacherName = draft.teacherName;
      _selectedSemester = draft.semester;
      _institution = draft.institution;
      _department = draft.department;
      _academicYear = draft.academicYear;
    } else {
      // Auto-retrieve from active student profile (Requirement 7 & 8)
      final account = Provider.of<AccountProvider>(context, listen: false).activeAccount;
      _selectedSemester = account.semester;
      _institution = account.studentInstitution.isNotEmpty ? account.studentInstitution : 'Department of CSE, BUET';
      _department = account.department.isNotEmpty ? account.department : 'Department of Computer Science & Engineering';
      _academicYear = account.academicYear.isNotEmpty ? account.academicYear : '2025-2026';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _fieldController.dispose();
    _roleController.dispose();
    _whySelectedController.dispose();
    _learnedSoFarController.dispose();
    _personalInterestsController.dispose();
    _questionsController.dispose();
    _descriptionController.dispose();
    _newAttachmentController.dispose();
    _newLinkController.dispose();
    super.dispose();
  }

  void _applyTemplate(AssignmentTemplateItem t) {
    setState(() {
      _templateType = context.isBangla ? t.titleBn : t.titleEn;
      _titleController.text = '${context.isBangla ? t.titleBn : t.titleEn} - ${_roleController.text.isNotEmpty ? _roleController.text : t.careerRole}';
      _fieldController.text = t.field;
      _roleController.text = t.careerRole;
      _whySelectedController.text = t.whySelected;
      _learnedSoFarController.text = t.learnedSoFar;
      _personalInterestsController.text = t.personalInterests;
      _questionsController.text = t.questionsDifficulties;
      _descriptionController.text = t.defaultDescription;
      _attachments = List.from(t.sampleAttachments);
      _links = List.from(t.sampleLinks);
    });
  }

  bool _isUploadingFile = false;

  void _addAttachment() {
    final text = _newAttachmentController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _attachments.add(text);
        _newAttachmentController.clear();
      });
    }
  }

  Future<void> _pickAndUploadAssignmentFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: [
        'pdf', 'doc', 'docx', 'ppt', 'pptx', 'xls', 'xlsx',
        'zip', 'rar', '7z', 'png', 'jpg', 'jpeg', 'txt', 'md', 'dart', 'py',
      ],
    );
    if (file == null) return;

    setState(() => _isUploadingFile = true);

    try {
      final supabaseUser = SupabaseAuthService.currentUser;
      String attachmentRef = file.name;
      if (supabaseUser != null && file.path != null) {
        final path = await SupabaseStorageService.uploadFile(
          file: File(file.path!),
          userId: supabaseUser.id,
          category: 'assignments',
        );
        attachmentRef = path;
      }
      setState(() {
        _attachments.add(attachmentRef);
        _isUploadingFile = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.isBangla
                ? 'ফাইল সফলভাবে আপলোড ও সংযুক্ত করা হয়েছে'
                : 'File successfully uploaded to private storage'),
            backgroundColor: AppColors.accentCyan,
          ),
        );
      }
    } catch (e) {
      setState(() => _isUploadingFile = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: ${e.toString().replaceAll("Exception: ", "")}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _addLink() {
    final text = _newLinkController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _links.add(text);
        _newLinkController.clear();
      });
    }
  }

  void _saveDraft() async {
    final account = Provider.of<AccountProvider>(context, listen: false).activeAccount;
    final assignmentProvider = Provider.of<AssignmentProvider>(context, listen: false);

    await assignmentProvider.createAssignment(
      studentId: account.studentId,
      studentName: account.name,
      studentAcademicLevel: '${account.academicLevel} (Sem $_selectedSemester)',
      semester: _selectedSemester,
      institution: _institution,
      department: _department,
      academicYear: _academicYear,
      assignmentCategory: _fieldController.text,
      teacherId: _selectedTeacherId,
      teacherName: _selectedTeacherName,
      title: _titleController.text.isEmpty ? 'Untitled Draft' : _titleController.text,
      templateType: _templateType,
      selectedField: _fieldController.text,
      selectedCareerRole: _roleController.text,
      whySelected: _whySelectedController.text,
      learnedSoFar: _learnedSoFarController.text,
      personalInterests: _personalInterestsController.text,
      questionsDifficulties: _questionsController.text,
      description: _descriptionController.text,
      attachments: _attachments,
      links: _links,
      isDraft: true,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.isBangla ? 'খসড়া সংরক্ষিত হয়েছে।' : 'Draft assignment saved successfully.')),
      );
      Navigator.of(context).pop();
    }
  }

  void _showPreviewAndConfirmDialog() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedTeacherId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('asn_no_connected_teachers')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final account = Provider.of<AccountProvider>(context, listen: false).activeAccount;
    final isBangla = context.isBangla;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.rate_review_outlined, color: AppColors.primaryLight, size: 26),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isBangla ? 'অ্যাসাইনমেন্ট জমা দেওয়ার চূড়ান্ত প্রিভিউ' : 'Final Submission Preview',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Academic Badge Block
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primaryLight.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${account.name} • ${account.studentId}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$_institution • $_department',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isBangla
                            ? 'সেমিস্টার: $_selectedSemesterম সেমিস্টার | শিক্ষাবর্ষ: $_academicYear'
                            : 'Semester: Semester $_selectedSemester | Term: $_academicYear',
                        style: const TextStyle(fontSize: 12, color: AppColors.accentCyan, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                _previewItem(ctx, isBangla ? 'অ্যাসাইনমেন্ট শিরোনাম' : 'Assignment Title', _titleController.text),
                _previewItem(ctx, isBangla ? 'ক্যাটাগরি / ডিসিপ্লিন' : 'Category / Field', _fieldController.text),
                _previewItem(ctx, isBangla ? 'নির্বাচিত শিক্ষক' : 'Selected Teacher', '$_selectedTeacherName ($_selectedTeacherId)'),
                _previewItem(ctx, isBangla ? 'লক্ষ্য ক্যারিয়ার' : 'Target Career Role', _roleController.text),
                _previewItem(ctx, isBangla ? 'কেন নির্বাচন করেছেন' : 'Motivation', _whySelectedController.text),
                _previewItem(ctx, isBangla ? 'যা শিখেছেন' : 'Knowledge Acquired', _learnedSoFarController.text),
                _previewItem(ctx, isBangla ? 'প্রশ্ন ও চ্যালেঞ্জ' : 'Questions & Inquiries', _questionsController.text),
                _previewItem(ctx, isBangla ? 'বর্ণনা' : 'Description', _descriptionController.text),

                if (_attachments.isNotEmpty)
                  _previewItem(ctx, isBangla ? 'সংযুক্ত ফাইল' : 'Attachments', _attachments.join(', ')),
                if (_links.isNotEmpty)
                  _previewItem(ctx, isBangla ? 'লিংক ও রিপোজিটরি' : 'Links & Repos', _links.join(', ')),

                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(isBangla ? 'সংশোধন করুন' : 'Edit', maxLines: 1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.send, size: 18),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _submitFinal();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryLight,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(isBangla ? 'নিশ্চিত ও জমা দিন' : 'Confirm & Submit', maxLines: 1),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _previewItem(BuildContext context, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryLight)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  void _submitFinal() async {
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final assignmentProvider = Provider.of<AssignmentProvider>(context, listen: false);
    final account = accountProvider.activeAccount;

    try {
      await assignmentProvider.createAssignment(
        studentId: account.studentId,
        studentName: account.name,
        studentAcademicLevel: '${account.academicLevel} (Sem $_selectedSemester)',
        semester: _selectedSemester,
        institution: _institution,
        department: _department,
        academicYear: _academicYear,
        assignmentCategory: _fieldController.text,
        teacherId: _selectedTeacherId,
        teacherName: _selectedTeacherName,
        title: _titleController.text.trim(),
        templateType: _templateType,
        selectedField: _fieldController.text.trim(),
        selectedCareerRole: _roleController.text.trim(),
        whySelected: _whySelectedController.text.trim(),
        learnedSoFar: _learnedSoFarController.text.trim(),
        personalInterests: _personalInterestsController.text.trim(),
        questionsDifficulties: _questionsController.text.trim(),
        description: _descriptionController.text.trim(),
        attachments: _attachments,
        links: _links,
        isDraft: false,
        accountProvider: accountProvider,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.isBangla
                  ? 'অ্যাসাইনমেন্ট সফলভাবে $_selectedTeacherName এর কাছে জমা দেওয়া হয়েছে।'
                  : 'Assignment successfully submitted to $_selectedTeacherName!',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Submission failed: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context);
    final account = accountProvider.activeAccount;
    final connectedTeachers = accountProvider.getConnectedTeachersForStudent(account.studentId);

    // Auto-select if 1 teacher
    if (_selectedTeacherId == null && connectedTeachers.isNotEmpty) {
      _selectedTeacherId = connectedTeachers.first.teacherId;
      _selectedTeacherName = connectedTeachers.first.teacherName;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('btn_create_assignment')),
        actions: [
          TextButton(
            onPressed: _saveDraft,
            child: Text(context.tr('btn_save_draft')),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mandatory Academic Profile Header Card (Requirement 7 & 8)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryLight.withOpacity(0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.badge_outlined, color: AppColors.primaryLight, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isBangla ? 'বাধ্যতামূলক শিক্ষার্থী অ্যাকাডেমিক তথ্য' : 'Mandatory Academic Information',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${account.name} (ID: ${account.studentId})',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      '$_institution • $_department',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 10),

                    // Semester Selector Row
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            isBangla ? 'অ্যাসাইনমেন্ট সেমিস্টার: ' : 'Assignment Semester: ',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<int>(
                          value: _selectedSemester,
                          isDense: true,
                          items: List.generate(8, (i) => i + 1).map((s) {
                            return DropdownMenuItem(
                              value: s,
                              child: Text(
                                isBangla ? '$sম সেমিস্টার' : 'Semester $s',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedSemester = val);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Template Selector Section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: AppColors.primaryLight, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isBangla ? 'রেডিমেড অ্যাসাইনমেন্ট টেমপ্লেট' : 'Ready-Made Templates (9 Options)',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _templateType,
                      isExpanded: true,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'Custom Assignment',
                          child: Text(context.tr('template_custom'), style: const TextStyle(fontSize: 12)),
                        ),
                        ...AssignmentTemplatesData.templates.map((t) {
                          final label = context.isBangla ? t.titleBn : t.titleEn;
                          return DropdownMenuItem(
                            value: label,
                            child: Text(label, style: const TextStyle(fontSize: 12)),
                          );
                        }).toList(),
                      ],
                      onChanged: (val) {
                        if (val == null) return;
                        if (val == 'Custom Assignment' || val == context.tr('template_custom')) {
                          setState(() => _templateType = 'Custom Assignment');
                        } else {
                          final match = AssignmentTemplatesData.templates.firstWhere(
                            (t) => (context.isBangla ? t.titleBn : t.titleEn) == val,
                          );
                          _applyTemplate(match);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Teacher Selector
              if (connectedTeachers.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentAmber.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.accentAmber.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: AppColors.accentAmber),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isBangla
                              ? 'আপনার কোনো শিক্ষক যুক্ত নেই। শিক্ষক যুক্ত করতে কানেক্ট বাটনে চাপুন।'
                              : 'You have no connected teachers yet. Connect with a faculty member first.',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const StudentTeachersScreen()),
                          );
                        },
                        child: Text(isBangla ? 'যুক্ত করুন' : 'Connect'),
                      ),
                    ],
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  value: _selectedTeacherId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.tr('asn_select_teacher'),
                    prefixIcon: const Icon(Icons.psychology),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  items: connectedTeachers.map((c) {
                    return DropdownMenuItem(
                      value: c.teacherId,
                      child: Text(
                        '${c.teacherName} (${c.teacherDesignation})',
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedTeacherId = val;
                      final t = connectedTeachers.firstWhere((c) => c.teacherId == val);
                      _selectedTeacherName = t.teacherName;
                    });
                  },
                  validator: (val) => val == null ? (isBangla ? 'শিক্ষক নির্বাচন আবশ্যক' : 'Teacher selection required') : null,
                ),

              const SizedBox(height: 14),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: context.tr('asn_title'),
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? (isBangla ? 'শিরোনাম আবশ্যক' : 'Title is required')
                    : null,
              ),
              const SizedBox(height: 14),

              // Field & Career Role
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _fieldController,
                      decoration: InputDecoration(
                        labelText: context.tr('asn_field'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _roleController,
                      decoration: InputDecoration(
                        labelText: context.tr('asn_career_role'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Why Selected
              TextFormField(
                controller: _whySelectedController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: context.tr('asn_why_selected'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 14),

              // Learned so far
              TextFormField(
                controller: _learnedSoFarController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: context.tr('asn_learned_so_far'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 14),

              // Questions & Difficulties
              TextFormField(
                controller: _questionsController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: context.tr('asn_questions_difficulties'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 14),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: context.tr('asn_description'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? (isBangla ? 'বিস্তারিত বিবরণ লিখুন' : 'Please provide description')
                    : null,
              ),
              const SizedBox(height: 16),

              // Attachments
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.tr('asn_attachments'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Flexible(
                    child: TextButton.icon(
                      onPressed: _isUploadingFile ? null : _pickAndUploadAssignmentFile,
                      icon: _isUploadingFile
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentCyan),
                            )
                          : const Icon(Icons.attach_file, size: 16, color: AppColors.accentCyan),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _isUploadingFile
                              ? (isBangla ? 'আপলোড হচ্ছে...' : 'Uploading...')
                              : (isBangla
                                  ? 'ফাইল/প্রজেক্ট বাছুন (PDF/DOC/ZIP)'
                                  : 'Pick File / Project (PDF/DOC/ZIP)'),
                          maxLines: 1,
                          style: const TextStyle(fontSize: 12, color: AppColors.accentCyan, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newAttachmentController,
                      decoration: InputDecoration(
                        hintText: 'e.g. project_report.pdf',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: AppColors.primaryLight),
                    onPressed: _addAttachment,
                  ),
                ],
              ),
              if (_attachments.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _attachments.map((att) {
                    return Chip(
                      label: Text(att, style: const TextStyle(fontSize: 11)),
                      deleteIcon: const Icon(Icons.close, size: 14),
                      onDeleted: () => setState(() => _attachments.remove(att)),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 14),

              // Links
              Text(
                context.tr('asn_links'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newLinkController,
                      decoration: InputDecoration(
                        hintText: 'e.g. https://github.com/my-project',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: AppColors.accentCyan),
                    onPressed: _addLink,
                  ),
                ],
              ),
              if (_links.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _links.map((lnk) {
                    return Chip(
                      label: Text(lnk, style: const TextStyle(fontSize: 11)),
                      deleteIcon: const Icon(Icons.close, size: 14),
                      onDeleted: () => setState(() => _links.remove(lnk)),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 24),

              // Final Submit Button (with Preview Confirmation)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _showPreviewAndConfirmDialog,
                  icon: const Icon(Icons.rate_review),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      isBangla ? 'প্রিভিউ দেখুন ও জমা দিন' : 'Preview & Submit Assignment',
                      maxLines: 1,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryLight,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
