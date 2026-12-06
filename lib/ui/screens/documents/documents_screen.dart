import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/document_model.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/services/supabase_auth_service.dart';
import 'package:cse_pathfinder/data/services/supabase_storage_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/document_provider.dart';
import 'package:cse_pathfinder/ui/screens/documents/document_viewer_screen.dart';
import 'package:cse_pathfinder/ui/widgets/user_profile_viewer_sheet.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int? _selectedSemester;
  String _selectedFileType = 'ALL';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _fileTypes = ['ALL', 'PDF', 'DOCX', 'PPTX', 'XLSX', 'IMAGE', 'ZIP', 'TEXT'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context);
    final docProvider = Provider.of<DocumentProvider>(context);
    final user = accountProvider.activeAccount;
    final currentUserId = user.isStudent
        ? user.studentId
        : (user.isTeacher ? user.teacherId : user.adminId);

    return Scaffold(
      appBar: AppBar(
        title: Text(isBangla ? 'ডকুমেন্টস ও ফাইল এক্সচেঞ্জ' : 'Academic Documents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: isBangla ? 'রিফ্রেশ করুন' : 'Refresh',
            onPressed: () => docProvider.syncFromSupabase(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primaryLight,
          tabs: [
            Tab(text: isBangla ? 'প্রাপ্ত ডকুমেন্টস' : 'Received'),
            Tab(text: isBangla ? 'প্রেরিত ডকুমেন্টস' : 'Sent'),
            Tab(text: isBangla ? 'স্টাডি মেটেরিয়ালস' : 'Study Materials'),
            Tab(text: isBangla ? 'অ্যাসাইনমেন্ট ফাইল' : 'Assignment Files'),
            Tab(text: isBangla ? 'আর্কাইভ' : 'Archived'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filter Toolbar (Semester + File Type + Search)
          _buildFilterBar(context, docProvider),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1. Received Documents
                _buildDocumentList(
                  context,
                  _filterDocs(docProvider.getReceivedDocuments(currentUserId, semester: _selectedSemester)),
                  emptyMessage: isBangla
                      ? 'কোনো প্রাপ্ত ডকুমেন্ট পাওয়া যায়নি'
                      : 'No received documents found',
                ),

                // 2. Sent Documents
                _buildDocumentList(
                  context,
                  _filterDocs(docProvider.getSentDocuments(currentUserId, semester: _selectedSemester)),
                  emptyMessage: isBangla
                      ? 'কোনো প্রেরিত ডকুমেন্ট পাওয়া যায়নি'
                      : 'No sent documents found',
                ),

                // 3. Shared Study Materials
                _buildDocumentList(
                  context,
                  _filterDocs(docProvider.getStudyMaterials(semester: _selectedSemester)),
                  emptyMessage: isBangla
                      ? 'কোনো স্টাডি মেটেরিয়াল পাওয়া যায়নি'
                      : 'No study materials found',
                ),

                // 4. Assignment Attachments
                _buildDocumentList(
                  context,
                  _filterDocs(docProvider.getAssignmentAttachments(semester: _selectedSemester)),
                  emptyMessage: isBangla
                      ? 'কোনো অ্যাসাইনমেন্ট ফাইল পাওয়া যায়নি'
                      : 'No assignment attachments found',
                ),

                // 5. Archived Documents
                _buildDocumentList(
                  context,
                  _filterDocs(docProvider.getArchivedDocuments(currentUserId)),
                  emptyMessage: isBangla
                      ? 'আর্কাইভে কোনো ডকুমেন্ট নেই'
                      : 'No archived documents',
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUploadDocumentSheet(context),
        backgroundColor: AppColors.primaryLight,
        icon: const Icon(Icons.upload_file, color: Colors.white),
        label: Text(
          isBangla ? 'ডকুমেন্ট পাঠান' : 'Send Document',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context, DocumentProvider docProvider) {
    final isBangla = context.isBangla;
    final theme = Theme.of(context);
    final availableSemesters = [1, 2, 3, 4, 5, 6, 7, 8];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(bottom: BorderSide(color: theme.dividerColor, width: 0.8)),
      ),
      child: Column(
        children: [
          // Search Box & Semester Dropdown
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: isBangla ? 'ডকুমেন্ট অনুসন্ধান...' : 'Search documents...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      contentPadding: EdgeInsets.zero,
                      filled: true,
                      fillColor: theme.scaffoldBackgroundColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Semester Dropdown
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedSemester != null ? AppColors.accentCyan : theme.dividerColor,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int?>(
                    value: _selectedSemester,
                    hint: Text(
                      isBangla ? 'সব সেমিস্টার' : 'All Semesters',
                      style: const TextStyle(fontSize: 13),
                    ),
                    icon: const Icon(Icons.filter_list, size: 18),
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(isBangla ? 'সব সেমিস্টার' : 'All Semesters'),
                      ),
                      ...availableSemesters.map((sem) => DropdownMenuItem<int?>(
                            value: sem,
                            child: Text(isBangla ? '$semম সেমিস্টার' : 'Semester $sem'),
                          )),
                    ],
                    onChanged: (val) => setState(() => _selectedSemester = val),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // File Type Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _fileTypes.map((type) {
                final isSelected = _selectedFileType == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(type),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedFileType = type);
                    },
                    selectedColor: AppColors.primaryLight.withOpacity(0.2),
                    checkmarkColor: AppColors.primaryLight,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.primaryLight : null,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  List<DocumentModel> _filterDocs(List<DocumentModel> docs) {
    return docs.where((doc) {
      if (_selectedFileType != 'ALL') {
        final typeUpper = doc.fileType.toUpperCase();
        if (_selectedFileType == 'ZIP') {
          if (typeUpper != 'ZIP' && typeUpper != 'ARCHIVE') return false;
        } else if (_selectedFileType == 'TEXT') {
          if (typeUpper != 'TEXT' && typeUpper != 'TXT' && typeUpper != 'CODE') {
            return false;
          }
        } else if (!typeUpper.contains(_selectedFileType)) {
          return false;
        }
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesTitle = doc.title.toLowerCase().contains(q);
        final matchesFileName = doc.fileName.toLowerCase().contains(q);
        final matchesSender = doc.senderName.toLowerCase().contains(q);
        if (!matchesTitle && !matchesFileName && !matchesSender) return false;
      }
      return true;
    }).toList();
  }

  Widget _buildDocumentList(
    BuildContext context,
    List<DocumentModel> docs, {
    required String emptyMessage,
  }) {
    if (docs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.folder_open_outlined, size: 56, color: Colors.grey.withOpacity(0.6)),
              const SizedBox(height: 14),
              Text(
                emptyMessage,
                style: const TextStyle(color: Colors.grey, fontSize: 15),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        return _buildDocumentCard(context, doc);
      },
    );
  }

  Widget _buildDocumentCard(BuildContext context, DocumentModel doc) {
    final theme = Theme.of(context);
    final isBangla = context.isBangla;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openInAppViewer(context, doc),
        child: Padding(
          padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // File Type Badge Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: doc.fileColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: doc.fileColor.withOpacity(0.3)),
                  ),
                  child: Icon(doc.fileIcon, color: doc.fileColor, size: 28),
                ),
                const SizedBox(width: 12),

                // Title & File info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doc.fileName,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodySmall?.color,
                          fontFamily: 'monospace',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _buildBadge(doc.formattedFileSize, Colors.blueGrey),
                          _buildBadge(
                            isBangla ? '${doc.semester}ম সেমিস্টার' : 'Sem ${doc.semester}',
                            AppColors.accentCyan,
                          ),
                          _buildBadge(doc.fileType, doc.fileColor),
                          if (doc.downloadCount > 0)
                            _buildBadge('↓ ${doc.downloadCount}', Colors.teal),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Sender / Recipient Info & Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(4),
                        onTap: doc.senderId.isEmpty
                            ? null
                            : () => showUserProfileSheet(
                                  context,
                                  roleId: doc.senderId,
                                  fallbackName: doc.senderRole == UserRole.teacher
                                      ? Provider.of<AccountProvider>(context, listen: false)
                                          .resolveTeacherDisplayName(doc.senderId, candidateName: doc.senderName)
                                      : Provider.of<AccountProvider>(context, listen: false)
                                          .resolveStudentDisplayName(doc.senderId, candidateName: doc.senderName),
                                  fallbackRole: doc.senderRole,
                                  fallbackInstitution: doc.institution,
                                  fallbackDepartment: doc.department,
                                ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person_outline, size: 13, color: AppColors.accentCyan),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${isBangla ? "প্রেরক" : "From"}: ${doc.senderRole == UserRole.teacher ? Provider.of<AccountProvider>(context, listen: false).resolveTeacherDisplayName(doc.senderId, candidateName: doc.senderName) : Provider.of<AccountProvider>(context, listen: false).resolveStudentDisplayName(doc.senderId, candidateName: doc.senderName)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.accentCyan,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(4),
                        onTap: (doc.recipientId.isEmpty || doc.recipientId == 'ALL')
                            ? null
                            : () => showUserProfileSheet(
                                  context,
                                  roleId: doc.recipientId,
                                  fallbackName: doc.recipientRole == UserRole.teacher
                                      ? Provider.of<AccountProvider>(context, listen: false)
                                          .resolveTeacherDisplayName(doc.recipientId, candidateName: doc.recipientName)
                                      : Provider.of<AccountProvider>(context, listen: false)
                                          .resolveStudentDisplayName(doc.recipientId, candidateName: doc.recipientName),
                                  fallbackRole: doc.recipientRole,
                                  fallbackInstitution: doc.institution,
                                  fallbackDepartment: doc.department,
                                ),
                        child: Text(
                          '${isBangla ? "প্রাপক" : "To"}: ${doc.recipientId == 'ALL' ? doc.recipientName : (doc.recipientRole == UserRole.teacher ? Provider.of<AccountProvider>(context, listen: false).resolveTeacherDisplayName(doc.recipientId, candidateName: doc.recipientName) : Provider.of<AccountProvider>(context, listen: false).resolveStudentDisplayName(doc.recipientId, candidateName: doc.recipientName))}',
                          style: TextStyle(
                            fontSize: 11,
                            color: doc.recipientId == 'ALL'
                                ? theme.textTheme.bodySmall?.color
                                : AppColors.primaryLight,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                // Action Buttons (Download, View, Archive)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.visibility_outlined, size: 20),
                      tooltip: isBangla ? 'অ্যাপে দেখুন' : 'View in App',
                      color: AppColors.accentCyan,
                      onPressed: () => _openInAppViewer(context, doc),
                    ),
                    IconButton(
                      icon: const Icon(Icons.download, size: 20),
                      tooltip: isBangla ? 'ডাউনলোড করুন' : 'Download',
                      color: AppColors.primaryLight,
                      onPressed: () => _downloadDocument(context, doc),
                    ),
                    IconButton(
                      icon: const Icon(Icons.info_outline, size: 20),
                      tooltip: isBangla ? 'বিবরণ' : 'Details',
                      onPressed: () => _showDocumentDetails(context, doc),
                    ),
                    IconButton(
                      icon: Icon(
                        doc.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
                        size: 20,
                      ),
                      tooltip: doc.isArchived
                          ? (isBangla ? 'আনআর্কাইভ' : 'Unarchive')
                          : (isBangla ? 'আর্কাইভ' : 'Archive'),
                      onPressed: () {
                        Provider.of<DocumentProvider>(context, listen: false).toggleArchive(doc.id);
                      },
                    ),
                  ],
                ),
              ],
            ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3), width: 0.6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  void _openInAppViewer(BuildContext context, DocumentModel doc) {
    final targetPath =
        doc.storagePath.isNotEmpty ? doc.storagePath : doc.fileName;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DocumentViewerScreen(
          filePathOrUrl: targetPath,
          fileName: doc.fileName,
          title: doc.title,
          documentId: doc.id,
        ),
      ),
    );
  }

  Future<void> _downloadDocument(BuildContext context, DocumentModel doc) async {
    final isBangla = context.isBangla;
    final docProvider = Provider.of<DocumentProvider>(context, listen: false);
    final targetPath =
        doc.storagePath.isNotEmpty ? doc.storagePath : doc.fileName;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isBangla
              ? '"${doc.fileName}" ডাউনলোড হচ্ছে...'
              : 'Downloading "${doc.fileName}"...',
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    final savedFile = await SupabaseStorageService.downloadToDevice(
      pathOrUrl: targetPath,
      fileName: doc.fileName,
    );

    if (savedFile != null) {
      await docProvider.recordDownload(doc.id);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                savedFile != null ? Icons.check_circle : Icons.error_outline,
                color: savedFile != null ? Colors.greenAccent : Colors.redAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  savedFile != null
                      ? (isBangla
                          ? '"${doc.fileName}" সংরক্ষিত হয়েছে: ${savedFile.path}'
                          : 'Saved "${doc.fileName}" to ${savedFile.path}')
                      : (isBangla
                          ? '"${doc.fileName}" ডাউনলোড করা যায়নি। ইন্টারনেট যাচাই করুন।'
                          : 'Could not download "${doc.fileName}". Check your connection.'),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.darkSurface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showDocumentDetails(BuildContext context, DocumentModel doc) {
    final isBangla = context.isBangla;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(doc.fileIcon, color: doc.fileColor, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      doc.title,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildDetailRow(isBangla ? 'ফাইলের নাম:' : 'File Name:', doc.fileName),
              _buildDetailRow(isBangla ? 'ফাইলের ধরন:' : 'MIME Type:', doc.mimeType),
              _buildDetailRow(isBangla ? 'ফাইলের আকার:' : 'Size:', doc.formattedFileSize),
              _buildDetailRow(isBangla ? 'সেমিস্টার:' : 'Semester:', 'Semester ${doc.semester}'),
              _buildDetailRow(isBangla ? 'প্রতিষ্ঠান:' : 'Institution:', doc.institution),
              _buildDetailRow(isBangla ? 'বিভাগ:' : 'Department:', doc.department),
              _buildDetailRow(isBangla ? 'প্রেরক:' : 'Sender:', '${doc.senderName} (${doc.senderId})'),
              _buildDetailRow(isBangla ? 'প্রাপক:' : 'Recipient:', '${doc.recipientName} (${doc.recipientId})'),
              if (doc.message.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  isBangla ? 'বার্তা / নির্দেশনা:' : 'Message / Instructions:',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(doc.message, style: const TextStyle(fontSize: 13)),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openInAppViewer(context, doc);
                      },
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(isBangla ? 'অ্যাপে দেখুন' : 'View in App'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _downloadDocument(context, doc);
                      },
                      icon: const Icon(Icons.download, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(isBangla ? 'ডাউনলোড' : 'Download'),
                      ),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryLight),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showUploadDocumentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => const _UploadDocumentSheet(),
    );
  }
}

class _UploadDocumentSheet extends StatefulWidget {
  const _UploadDocumentSheet();

  @override
  State<_UploadDocumentSheet> createState() => _UploadDocumentSheetState();
}

class _UploadDocumentSheetState extends State<_UploadDocumentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  // Real file picker state
  PlatformFile? _pickedFile;
  bool _isUploading = false;

  int _selectedSemester = 4;
  String? _selectedRecipientId;
  String? _selectedRecipientName;
  DocumentCategory _selectedCategory = DocumentCategory.studyMaterial;

  @override
  void initState() {
    super.initState();
    final account = Provider.of<AccountProvider>(context, listen: false).activeAccount;
    _selectedSemester = account.semester;

    if (account.isStudent) {
      _selectedCategory = DocumentCategory.studentSubmission;
    } else {
      _selectedCategory = DocumentCategory.studyMaterial;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: [
        'pdf', 'doc', 'docx', 'ppt', 'pptx', 'xls', 'xlsx',
        'png', 'jpg', 'jpeg', 'webp',
        'zip', 'rar', '7z', 'tar', 'gz',
        'txt', 'md', 'csv', 'json', 'dart', 'py', 'java', 'c', 'cpp', 'js', 'html', 'css',
      ],
    );
    if (result != null) {
      setState(() => _pickedFile = result);
    }
  }

  String _fileExtToType(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return 'PDF';
      case 'doc':
      case 'docx':
        return 'DOCX';
      case 'ppt':
      case 'pptx':
        return 'PPTX';
      case 'xls':
      case 'xlsx':
        return 'XLSX';
      case 'zip':
        return 'ZIP';
      case 'rar':
      case '7z':
      case 'tar':
      case 'gz':
        return 'ARCHIVE';
      case 'txt':
      case 'md':
      case 'csv':
      case 'json':
      case 'dart':
      case 'py':
      case 'java':
      case 'c':
      case 'cpp':
      case 'js':
      case 'html':
      case 'css':
        return 'TEXT';
      default:
        return 'IMAGE';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context);
    final user = accountProvider.activeAccount;
    final isStudent = user.isStudent;

    final connectedTeachers = isStudent
        ? accountProvider.getConnectedTeachersForStudent(user.studentId)
        : [];
    final connectedStudents = !isStudent
        ? accountProvider.getConnectedStudentsForTeacher(user.teacherId)
        : [];

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBangla ? 'ডকুমেন্ট আপলোড ও পাঠান' : 'Upload & Exchange Document',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: isBangla ? 'ডকুমেন্টের শিরোনাম' : 'Document Title',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? (isBangla ? 'অনুগ্রহ করে শিরোনাম লিখুন' : 'Please enter title')
                    : null,
              ),
              const SizedBox(height: 14),

              // File Selection
              Text(
                isBangla ? 'ফাইল নির্বাচন করুন (PDF, DOCX, PPTX, XLSX, Image):' : 'Select File:',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              // Real File Picker Button
              GestureDetector(
                onTap: _pickFile,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _pickedFile != null
                          ? AppColors.accentCyan
                          : Theme.of(context).dividerColor,
                    ),
                    color: _pickedFile != null
                        ? AppColors.accentCyan.withOpacity(0.07)
                        : null,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _pickedFile != null ? Icons.check_circle : Icons.upload_file,
                        size: 20,
                        color: _pickedFile != null
                            ? AppColors.accentCyan
                            : Theme.of(context).iconTheme.color,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _pickedFile != null
                              ? _pickedFile!.name
                              : (isBangla
                                  ? 'ফাইল নির্বাচন করুন (PDF, DOCX, PPTX, XLSX, Image)'
                                  : 'Tap to pick a file (PDF, DOCX, PPTX, XLSX, Image)'),
                          style: TextStyle(
                            fontSize: 13,
                            color: _pickedFile != null
                                ? AppColors.accentCyan
                                : Theme.of(context).textTheme.bodySmall?.color,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_pickedFile != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(() => _pickedFile = null),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Semester & Recipient Row
              Row(
                children: [
                  // Semester Dropdown
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isBangla ? 'সেমিস্টার:' : 'Semester:',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<int>(
                          value: _selectedSemester,
                          isExpanded: true,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          items: List.generate(8, (i) => i + 1).map((s) {
                            return DropdownMenuItem(
                              value: s,
                              child: Text(
                                'Sem $s',
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedSemester = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Recipient Dropdown
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isBangla ? 'প্রাপক নির্বাচন:' : 'Recipient:',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: _selectedRecipientId,
                          isExpanded: true,
                          hint: Text(
                            isBangla ? 'প্রাপক বাছুন' : 'Select Recipient',
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          items: [
                            if (!isStudent)
                              DropdownMenuItem(
                                value: 'ALL',
                                child: Text(
                                  isBangla ? 'সকল শিক্ষার্থী (ব্রডকাস্ট)' : 'All Students (Broadcast)',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            if (isStudent)
                              ...connectedTeachers.map((c) => DropdownMenuItem(
                                    value: c.teacherId,
                                    child: Text(
                                      c.teacherName,
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )),
                            if (!isStudent)
                              ...connectedStudents.map((c) => DropdownMenuItem(
                                    value: c.studentId,
                                    child: Text(
                                      c.studentName,
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedRecipientId = val;
                              if (val == 'ALL') {
                                _selectedRecipientName = 'All Students';
                              } else if (isStudent) {
                                final t = connectedTeachers.firstWhere((c) => c.teacherId == val);
                                _selectedRecipientName = t.teacherName;
                              } else {
                                final s = connectedStudents.firstWhere((c) => c.studentId == val);
                                _selectedRecipientName = s.studentName;
                              }
                            });
                          },
                          validator: (val) => val == null
                              ? (isBangla ? 'প্রাপক নির্বাচন করুন' : 'Select recipient')
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Message field
              TextFormField(
                controller: _messageController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: isBangla ? 'বার্তা বা নির্দেশনা (ঐচ্ছিক)' : 'Message or Note (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isUploading ? null : _submitDocument,
                  icon: _isUploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _isUploading
                        ? (isBangla ? 'আপলোড হচ্ছে...' : 'Uploading...')
                        : (isBangla ? 'ডকুমেন্ট প্রেরণ করুন' : 'Send Document Now'),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitDocument() async {
    if (!_formKey.currentState!.validate()) return;

    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final docProvider = Provider.of<DocumentProvider>(context, listen: false);
    final user = accountProvider.activeAccount;
    final isBangla = context.isBangla;

    if (_selectedRecipientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isBangla ? 'অনুগ্রহ করে প্রাপক নির্বাচন করুন' : 'Please select a recipient'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isBangla ? 'অনুগ্রহ করে একটি ফাইল নির্বাচন করুন' : 'Please select a file first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    final senderId = user.isStudent ? user.studentId : user.teacherId;
    final senderRole = user.isStudent ? UserRole.student : UserRole.teacher;
    final recipientRole = user.isStudent ? UserRole.teacher : UserRole.student;

    String? storagePath;
    final fileName = _pickedFile!.name;
    final fileExt = fileName.contains('.') ? fileName.split('.').last : '';
    final fileType = _fileExtToType(fileExt);
    final fileSizeBytes = _pickedFile!.lengthSync() ?? 0;

    // Upload to private Supabase Storage bucket 'assignments'
    final supabaseUser = SupabaseAuthService.currentUser;
    if (supabaseUser != null && _pickedFile!.path != null) {
      try {
        storagePath = await SupabaseStorageService.uploadFile(
          file: File(_pickedFile!.path!),
          userId: supabaseUser.id,
          category: 'documents',
        );
      } catch (e) {
        setState(() => _isUploading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Upload failed: ${e.toString().replaceAll("Exception: ", "")}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        return;
      }
    }

    try {
      await docProvider.uploadDocument(
        title: _titleController.text.trim(),
        fileName: fileName,
        fileType: fileType,
        fileSizeBytes: fileSizeBytes,
        senderId: senderId,
        senderName: user.name,
        senderRole: senderRole,
        recipientId: _selectedRecipientId!,
        recipientName: _selectedRecipientName ?? 'Teacher',
        recipientRole: recipientRole,
        category: _selectedCategory,
        semester: _selectedSemester,
        institution: user.isStudent ? user.studentInstitution : user.institution,
        department: user.department,
        message: _messageController.text.trim(),
        accountProvider: accountProvider,
        storagePath: storagePath,
      );

      if (mounted) {
        setState(() => _isUploading = false);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isBangla
                  ? 'ডকুমেন্ট সফলভাবে পাঠানো হয়েছে!'
                  : 'Document successfully uploaded and sent!',
            ),
            backgroundColor: AppColors.accentCyan,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString().replaceAll("Exception: ", "")}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}
