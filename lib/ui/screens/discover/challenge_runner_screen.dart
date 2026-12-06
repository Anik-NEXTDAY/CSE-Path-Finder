import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/practical_challenge.dart';
import '../../../providers/user_profile_provider.dart';
import '../../widgets/section_header.dart';

class ChallengeRunnerScreen extends StatefulWidget {
  final PracticalChallenge challenge;

  const ChallengeRunnerScreen({super.key, required this.challenge});

  @override
  State<ChallengeRunnerScreen> createState() => _ChallengeRunnerScreenState();
}

class _ChallengeRunnerScreenState extends State<ChallengeRunnerScreen> {
  // Challenge State variables
  String? _selectedIp;
  bool? _isVerifiedSuccess;
  double _aiThreshold = 0.50;
  bool _hasExecutedSql = false;
  String? _selectedNetworkAnswer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userProfile = Provider.of<UserProfileProvider>(context);
    final isAlreadyCompleted = userProfile.profile.completedChallengeIds.contains(widget.challenge.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.challenge.field),
        actions: [
          if (isAlreadyCompleted || _isVerifiedSuccess == true)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accentEmerald.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.check, size: 14, color: AppColors.accentEmerald),
                      SizedBox(width: 4),
                      Text('Completed', style: TextStyle(color: AppColors.accentEmerald, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Objective card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.challenge.difficulty,
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Interactive Micro-Lab',
                          style: TextStyle(color: theme.primaryColor, fontSize: 11, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.challenge.title,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.challenge.objective,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Scenario Context
            const SectionHeader(title: 'Mission Scenario'),
            Text(widget.challenge.scenarioContext, style: theme.textTheme.bodyMedium),

            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentIndigo.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.accentIndigo.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: AppColors.accentIndigo),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Prerequisite: ${widget.challenge.requiredKnowledge}',
                      style: const TextStyle(fontSize: 12, color: AppColors.accentIndigo),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Interactive Workspace based on challenge type
            const SectionHeader(title: 'Interactive Sandbox Workspace'),
            _buildInteractiveWorkspace(context),

            const SizedBox(height: 24),

            // Verification Result Box
            if (_isVerifiedSuccess != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isVerifiedSuccess!
                      ? AppColors.accentEmerald.withOpacity(0.1)
                      : AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isVerifiedSuccess! ? AppColors.accentEmerald : AppColors.error,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isVerifiedSuccess! ? Icons.check_circle : Icons.error_outline,
                          color: _isVerifiedSuccess! ? AppColors.accentEmerald : AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isVerifiedSuccess! ? 'Challenge Solved Successfully!' : 'Incorrect Analysis - Try Again',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _isVerifiedSuccess! ? AppColors.accentEmerald : AppColors.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.challenge.expectedOutput,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Reflection Questions
            const SectionHeader(title: 'Reflection & Critical Thinking'),
            ...widget.challenge.reflectionQuestions.map((q) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.help_outline, size: 16, color: AppColors.accentAmber),
                    const SizedBox(width: 8),
                    Expanded(child: Text(q, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Next Steps
            const SectionHeader(title: 'Suggested Next Steps'),
            ...widget.challenge.suggestedNextSteps.map((step) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.primaryLight),
                    const SizedBox(width: 8),
                    Expanded(child: Text(step, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveWorkspace(BuildContext context) {
    switch (widget.challenge.interactiveType) {
      case 'security_hash':
        return _buildSecurityLogWorkspace();
      case 'sql_query':
        return _buildSqlQueryWorkspace();
      case 'ai_classifier':
        return _buildAiClassifierWorkspace();
      case 'network_packet':
        return _buildNetworkPacketWorkspace();
      default:
        return const Text('Interactive challenge ready.');
    }
  }

  // Workspace 1: Cybersecurity Log Triage
  Widget _buildSecurityLogWorkspace() {
    final logs = widget.challenge.simulationData['logs'] as List<dynamic>;
    final correctIp = widget.challenge.simulationData['correctIp'] as String;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: const Text(
                  'auth.log (Raw Stream)',
                  style: TextStyle(fontFamily: 'monospace', color: AppColors.primaryLight, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Text('Tap the Attacker IP below', style: TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
          const Divider(color: AppColors.darkBorder),
          ...logs.map((log) {
            final isFail = (log['status'] as String).contains('FAILED');
            final ip = log['ip'] as String;
            final isSelected = _selectedIp == ip;

            return InkWell(
              onTap: () {
                setState(() {
                  _selectedIp = ip;
                  _isVerifiedSuccess = (ip == correctIp);
                });
                if (_isVerifiedSuccess == true) {
                  Provider.of<UserProfileProvider>(context, listen: false).markChallengeCompleted(widget.challenge.id);
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Text(
                  '[${log['time']}] user=${log['user']} ip=$ip status=${log['status']} origin=${log['country']}',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: isSelected
                        ? AppColors.accentAmber
                        : isFail
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF10B981),
                    backgroundColor: isSelected ? Colors.white12 : Colors.transparent,
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // Workspace 2: SQL Query Simulator
  Widget _buildSqlQueryWorkspace() {
    final query = widget.challenge.simulationData['initialQuery'] as String;
    final table = widget.challenge.simulationData['mockTable'] as List<dynamic>;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              query,
              style: const TextStyle(fontFamily: 'monospace', color: AppColors.primaryLight, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _hasExecutedSql = true;
                _isVerifiedSuccess = true;
              });
              Provider.of<UserProfileProvider>(context, listen: false).markChallengeCompleted(widget.challenge.id);
            },
            icon: const Icon(Icons.play_arrow, size: 16),
            label: const Text('Execute SQL Query'),
          ),
          if (_hasExecutedSql) ...[
            const SizedBox(height: 14),
            const Text('Query Results (3 rows returned):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Oxygen Level')),
                  DataColumn(label: Text('Triage Score')),
                  DataColumn(label: Text('ICU Bed Allocation')),
                ],
                rows: table.where((row) => (row['oxygen_level'] as int) < 92 || (row['triage_score'] as int) == 1).map((row) {
                  return DataRow(
                    cells: [
                      DataCell(Text(row['name'])),
                      DataCell(Text('${row['oxygen_level']}%')),
                      DataCell(Text('${row['triage_score']}')),
                      DataCell(
                        Text(
                          row['icu'],
                          style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Workspace 3: AI Fraud Boundary Simulator
  Widget _buildAiClassifierWorkspace() {
    // Dynamic calculation based on slider
    final caughtFrauds = (100 * (1.15 - _aiThreshold * 0.9)).clamp(10, 100).toInt();
    final falseRejections = (9900 * ((1.0 - _aiThreshold) * 0.08)).clamp(0, 800).toInt();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text('Probability Threshold:'),
              ),
              Text(
                _aiThreshold.toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryLight, fontSize: 16),
              ),
            ],
          ),
          Slider(
            value: _aiThreshold,
            min: 0.10,
            max: 0.90,
            divisions: 16,
            activeColor: AppColors.primaryLight,
            onChanged: (val) {
              setState(() {
                _aiThreshold = val;
                if (_aiThreshold >= 0.35 && _aiThreshold <= 0.45) {
                  _isVerifiedSuccess = true;
                  Provider.of<UserProfileProvider>(context, listen: false).markChallengeCompleted(widget.challenge.id);
                } else {
                  _isVerifiedSuccess = false;
                }
              });
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentEmerald.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text('$caughtFrauds / 100', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.accentEmerald)),
                      const Text('Frauds Caught', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text('$falseRejections / 9,900', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.error)),
                      const Text('Honest Users Blocked', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Tip: Try setting threshold between 0.35 and 0.45 to optimize fraud recall while minimizing false rejections.',
            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.darkTextSecondary),
          ),
        ],
      ),
    );
  }

  // Workspace 4: Network Subnet Packet Route
  Widget _buildNetworkPacketWorkspace() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Question: Can 192.168.10.45/26 talk directly to 192.168.10.75 without passing through a router?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 12),
          RadioListTile<String>(
            title: const Text('Yes: Both IPs start with 192.168.10.x, so they are in the same broadcast domain.', style: TextStyle(fontSize: 12)),
            value: 'same',
            groupValue: _selectedNetworkAnswer,
            onChanged: (val) {
              setState(() {
                _selectedNetworkAnswer = val;
                _isVerifiedSuccess = false;
              });
            },
          ),
          RadioListTile<String>(
            title: const Text('No: Under /26 (mask 255.255.255.192), block size is 64. IP .45 is in Subnet 0-63, while IP .75 is in Subnet 64-127. They MUST cross a router.', style: TextStyle(fontSize: 12)),
            value: 'different',
            groupValue: _selectedNetworkAnswer,
            onChanged: (val) {
              setState(() {
                _selectedNetworkAnswer = val;
                _isVerifiedSuccess = true;
              });
              Provider.of<UserProfileProvider>(context, listen: false).markChallengeCompleted(widget.challenge.id);
            },
          ),
        ],
      ),
    );
  }
}
