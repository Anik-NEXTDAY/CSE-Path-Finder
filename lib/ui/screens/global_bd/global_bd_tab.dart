import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/url_helper.dart';
import '../../../data/repositories/higher_studies_data.dart';
import '../../../data/repositories/scholarships_data.dart';
import '../../../data/repositories/bd_gov_data.dart';
import '../../../data/repositories/global_jobs_data.dart';
import '../../widgets/language_switcher_button.dart';
import 'scholarship_detail_screen.dart';
import 'gov_facility_detail_screen.dart';

class GlobalBdTab extends StatefulWidget {
  const GlobalBdTab({super.key});

  @override
  State<GlobalBdTab> createState() => _GlobalBdTabState();
}

class _GlobalBdTabState extends State<GlobalBdTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCountryFilter = 'All Countries';
  bool _onlyUndergradEligible = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('nav_global_bd')),
        actions: const [
          LanguageSwitcherButton(),
          SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.primaryLight,
          labelColor: AppColors.primaryLight,
          unselectedLabelColor: AppColors.darkTextSecondary,
          tabs: const [
            Tab(text: 'Higher Studies'),
            Tab(text: 'Scholarships'),
            Tab(text: 'BD Gov Facilities'),
            Tab(text: 'Global Jobs & Visas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHigherStudiesTab(),
          _buildScholarshipsTab(),
          _buildGovFacilitiesTab(),
          _buildGlobalJobsTab(),
        ],
      ),
    );
  }

  // Sub-Tab 1: Higher Studies
  Widget _buildHigherStudiesTab() {
    final filteredPrograms = HigherStudiesData.programs.where((p) {
      if (_selectedCountryFilter == 'All Countries') return true;
      return p.country == _selectedCountryFilter;
    }).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: AppConstants.destinationCountries.map((c) {
              final isSelected = _selectedCountryFilter == c;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: FilterChip(
                  label: Text(c, style: const TextStyle(fontSize: 11)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() => _selectedCountryFilter = c);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: filteredPrograms.length,
            itemBuilder: (context, index) {
              final prog = filteredPrograms[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              prog.universityName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${prog.country} (${prog.city})',
                              style: const TextStyle(color: AppColors.primaryLight, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${prog.degreeType} - ${prog.programTitle}',
                        style: const TextStyle(color: AppColors.accentCyan, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Requirements: ${prog.academicPrerequisites}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'English: ${prog.englishRequirements} | GRE: ${prog.greRequirement}',
                        style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tuition: ${prog.tuitionFees}',
                        style: const TextStyle(fontSize: 11, color: AppColors.accentEmerald, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Deadline: ${prog.applicationDeadline}',
                              style: const TextStyle(fontSize: 10, color: AppColors.darkTextSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => UrlHelper.launchURL(context, prog.officialUrl),
                            icon: const Icon(Icons.open_in_new, size: 14),
                            label: const Text('Official Portal', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Sub-Tab 2: Verified Scholarships
  Widget _buildScholarshipsTab() {
    final filteredScholarships = ScholarshipsData.scholarships.where((s) {
      if (_onlyUndergradEligible && !s.isEligibleDuringUndergrad) return false;
      return true;
    }).toList();

    return Column(
      children: [
        // Undergrad filter toggle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  '🎓 Undergrad Final Year Eligible Only',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: _onlyUndergradEligible,
                activeColor: AppColors.primaryLight,
                onChanged: (val) {
                  setState(() => _onlyUndergradEligible = val);
                },
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: filteredScholarships.length,
            itemBuilder: (context, index) {
              final item = filteredScholarships[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ScholarshipDetailScreen(scholarship: item),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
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
                                  color: AppColors.accentAmber.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.degreeLevel,
                                  style: const TextStyle(
                                    color: AppColors.accentAmber,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: item.isEligibleDuringUndergrad
                                    ? AppColors.accentEmerald.withOpacity(0.15)
                                    : AppColors.darkCard,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.isEligibleDuringUndergrad
                                    ? 'Undergrads Eligible'
                                    : 'Work Experience Req',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: item.isEligibleDuringUndergrad
                                      ? AppColors.accentEmerald
                                      : AppColors.darkTextSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Destination: ${item.fundingCountry} • Provider: ${item.scholarshipProvider}',
                          style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.fundingCoverage,
                          style: const TextStyle(fontSize: 12, color: AppColors.accentEmerald, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Verified ${item.lastVerificationDate}',
                                style: const TextStyle(fontSize: 10, color: AppColors.darkTextSecondary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Text('View Full Requirements', style: TextStyle(color: AppColors.primaryLight, fontSize: 11, fontWeight: FontWeight.bold)),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward, size: 12, color: AppColors.primaryLight),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Sub-Tab 3: Bangladesh Gov Facilities
  Widget _buildGovFacilitiesTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: BangladeshGovData.facilities.length,
      itemBuilder: (context, index) {
        final fac = BangladeshGovData.facilities[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => GovFacilityDetailScreen(facility: fac)),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accentEmerald.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          fac.category,
                          style: const TextStyle(
                            color: AppColors.accentEmerald,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      Text(
                        'Status: ${fac.currentStatus}',
                        style: const TextStyle(fontSize: 10, color: AppColors.primaryLight, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    fac.programName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fac.governmentOrganization,
                    style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    fac.purposeAndBenefits,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Financial: ${fac.financialBenefits}',
                          style: const TextStyle(fontSize: 11, color: AppColors.accentAmber, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 14, color: AppColors.primaryLight),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Sub-Tab 4: Global Jobs & Intelligence
  Widget _buildGlobalJobsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: GlobalJobsData.markets.length,
      itemBuilder: (context, index) {
        final market = GlobalJobsData.markets[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${market.country} (${market.region})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Market Intel', style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text('🔥 High-Demand Roles:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 4),
                Text(market.highDemandRoles.join(' • '), style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                const Divider(height: 20),
                const Text('🛂 Visa & Work Authorization Pathway:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.accentCyan)),
                const SizedBox(height: 4),
                Text(market.visaAndWorkAuthorization, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                const Divider(height: 20),
                const Text('📄 CV & Technical Interview Format:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 4),
                Text('${market.cvAndResumeStandards}\nProcess: ${market.interviewProcessBreakdown}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                const Divider(height: 20),
                const Text('💰 Salary Benchmark & Cost Nuance:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.accentEmerald)),
                const SizedBox(height: 4),
                Text(market.averageSalaryBenchmark, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
              ],
            ),
          ),
        );
      },
    );
  }
}
