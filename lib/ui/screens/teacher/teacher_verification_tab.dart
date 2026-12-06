import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';

class TeacherVerificationTab extends StatefulWidget {
  const TeacherVerificationTab({super.key});

  @override
  State<TeacherVerificationTab> createState() => _TeacherVerificationTabState();
}

class _TeacherVerificationTabState extends State<TeacherVerificationTab> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _instController;
  late TextEditingController _emailController;
  late TextEditingController _designationController;
  late TextEditingController _qualificationsController;
  late TextEditingController _docsController;
  late TextEditingController _proofDescController;

  @override
  void initState() {
    super.initState();
    final teacher = Provider.of<AccountProvider>(context, listen: false).activeAccount;
    _instController = TextEditingController(text: teacher.institution);
    _emailController = TextEditingController(text: teacher.officialEmail.isNotEmpty ? teacher.officialEmail : teacher.email);
    _designationController = TextEditingController(text: teacher.designation);
    _qualificationsController = TextEditingController(text: teacher.qualifications);
    _docsController = TextEditingController(text: 'Faculty ID Card, Appointment Letter');
    _proofDescController = TextEditingController(text: 'Official institutional portal listing and active departmental profile.');
  }

  @override
  void dispose() {
    _instController.dispose();
    _emailController.dispose();
    _designationController.dispose();
    _qualificationsController.dispose();
    _docsController.dispose();
    _proofDescController.dispose();
    super.dispose();
  }

  void _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final docs = _docsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    await accountProvider.submitVerificationApplication(
      institution: _instController.text.trim(),
      officialEmail: _emailController.text.trim(),
      designation: _designationController.text.trim(),
      qualifications: _qualificationsController.text.trim(),
      documentTitles: docs,
      proofDescription: _proofDescController.text.trim(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.isBangla
              ? 'ভেরিফিকেশন আবেদন জমা দেওয়া হয়েছে। প্রশাসক শীঘ্রই যাচাই করবেন।'
              : 'Verification application submitted! Academic administrators will review shortly.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final teacher = accountProvider.activeAccount;
    final status = teacher.verificationStatus;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('nav_verification_status')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner Card
            if (status == VerificationStatus.verified)
              _buildVerifiedBanner(context, teacher)
            else if (status == VerificationStatus.pending)
              _buildPendingBanner(context, teacher)
            else if (status == VerificationStatus.rejected)
              _buildRejectedBanner(context, teacher)
            else
              _buildNotVerifiedBanner(context),

            const SizedBox(height: 20),

            // Explanatory Card (What Verification Means & Security)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.shield_outlined, color: AppColors.accentCyan, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Faculty Verification Standards',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('verif_unverified_note'),
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  const Text(
                    'Security & Privacy Guarantee:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Identification credentials and official appointment letters are reviewed exclusively by authorized Academic Board administrators.\n'
                    '• Documents are never publicly disclosed to students or external parties.\n'
                    '• Institutional email domains (.edu, .ac.bd, .ac) receive priority verification.',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Form to Request Verification (shown when not verified or rejected)
            if (status != VerificationStatus.verified && status != VerificationStatus.pending) ...[
              Text(
                context.tr('verif_form_title'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _instController,
                      decoration: InputDecoration(
                        labelText: context.tr('verif_inst_name'),
                        prefixIcon: const Icon(Icons.account_balance_outlined),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Institution is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: context.tr('verif_inst_email'),
                        prefixIcon: const Icon(Icons.alternate_email),
                        hintText: 'e.g. faculty@cse.buet.ac.bd',
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Official institutional email is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _designationController,
                      decoration: InputDecoration(
                        labelText: context.tr('verif_designation'),
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Designation is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _qualificationsController,
                      decoration: InputDecoration(
                        labelText: context.tr('verif_qualifications'),
                        prefixIcon: const Icon(Icons.school_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _docsController,
                      decoration: InputDecoration(
                        labelText: context.isBangla ? 'সনদ ও নথিপত্রের শিরোনাম' : 'Supporting Credentials & Certificates',
                        prefixIcon: const Icon(Icons.file_present_outlined),
                        hintText: 'e.g. Faculty ID Card, PhD Certificate',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _proofDescController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: context.tr('verif_docs_proof'),
                        alignLabelWithHint: true,
                        hintText: 'Official institutional directory URL or appointment reference details...',
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.verified_outlined),
                        label: Text(context.tr('btn_apply_verification')),
                        onPressed: _submitApplication,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifiedBanner(BuildContext context, UserAccount teacher) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.accentCyan.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentCyan.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified, color: AppColors.accentCyan, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('verif_badge_title'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      'Verified Affiliation: ${teacher.institution}',
                      style: const TextStyle(fontSize: 12, color: AppColors.accentCyan),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            teacher.verificationNotes ?? 'Official credentials and university institutional appointment confirmed.',
            style: const TextStyle(fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingBanner(BuildContext context, UserAccount teacher) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.accentAmber.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentAmber.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.hourglass_top, color: AppColors.accentAmber, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('verif_pending'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.accentAmber),
                    ),
                    const Text(
                      'Your application is under evaluation by the Academic Board.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Target Institution: ${teacher.institution}\nOfficial Email: ${teacher.officialEmail}',
            style: const TextStyle(fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildRejectedBanner(BuildContext context, UserAccount teacher) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cancel_outlined, color: AppColors.error, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr('verif_rejected'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.error),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Reason: ${teacher.rejectionReason ?? "Supporting institutional credentials did not match official records. You may update and resubmit."}',
            style: const TextStyle(fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildNotVerifiedBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_outlined, color: Colors.grey, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('verif_not_verified'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  context.isBangla
                      ? 'আপনার ফ্যাকাল্টি ভেরিফিকেশন আবেদন জমা দিতে নিচের ফর্মটি পূরণ করুন।'
                      : 'Complete the form below to request verified faculty status.',
                  style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
