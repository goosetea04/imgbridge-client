import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  String _filter = 'All';
  static const _filters = ['All', 'QLD', 'VIC', 'NSW', 'SA', 'Regional'];

  @override
  Widget build(BuildContext context) {
    final allJobs = context.watch<AppState>().jobs;
    final jobs = _filter == 'All'
        ? allJobs
        : _filter == 'Regional'
            ? allJobs.where((j) => j.isRegional).toList()
            : allJobs.where((j) => j.state == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jobs & Employers'),
        actions: [
          IconButton(icon: const Icon(Icons.tune_rounded, size: 20), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Filter bar
          Container(
            height: 52,
            color: AppTheme.cardBg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => FilterPill(
                label: _filters[i],
                selected: _filters[i] == _filter,
                onTap: () => setState(() => _filter = _filters[i]),
              ),
            ),
          ),
          const Divider(height: 0.5),
          Expanded(
            child: jobs.isEmpty
                ? const Center(child: Text('No listings for this filter.', style: TextStyle(color: AppTheme.textTertiary)))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: jobs.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      if (i == jobs.length) return const SizedBox(height: 68);
                      final job = jobs[i];
                      final realIndex = allJobs.indexOf(job);
                      return _JobCard(job: job, realIndex: realIndex);
                    },
                  ),
          ),
          const CrisisFooter(),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final JobListing job;
  final int realIndex;
  const _JobCard({required this.job, required this.realIndex});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _showDetail(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ContentTypeChip(job.isEducational ? ContentType.educational : ContentType.employer),
                const Spacer(),
                if (job.isVerified)
                  Row(children: [
                    const Icon(Icons.verified_rounded, size: 14, color: AppTheme.brandGreen),
                    const SizedBox(width: 3),
                    const Text('Verified', style: TextStyle(fontSize: 11, color: AppTheme.brandGreen, fontWeight: FontWeight.w500)),
                  ]),
                if (job.rating != null)
                  Row(children: [
                    const Icon(Icons.star_rounded, size: 14, color: AppTheme.amber),
                    const SizedBox(width: 3),
                    Text(job.rating!, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                  ]),
              ],
            ),
            const SizedBox(height: 8),
            Text(job.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.2)),
            const SizedBox(height: 3),
            Text(job.org, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 13, color: AppTheme.textTertiary),
                const SizedBox(width: 3),
                Text(job.location, style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: job.tags.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.border)),
                child: Text(t, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.62,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, ctrl) {
          return Consumer<AppState>(
            builder: (_, state, __) {
              final j = state.jobs[realIndex];
              return ListView(
                controller: ctrl,
                padding: const EdgeInsets.all(20),
                children: [
                  Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 20),
                  ContentTypeChip(j.isEducational ? ContentType.educational : ContentType.employer),
                  const SizedBox(height: 10),
                  Text(j.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.3)),
                  const SizedBox(height: 4),
                  Text(j.org, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.location_on_rounded, size: 14, color: AppTheme.textTertiary),
                    const SizedBox(width: 4),
                    Text(j.location, style: const TextStyle(fontSize: 13, color: AppTheme.textTertiary)),
                  ]),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text('About this role', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  const Text(
                    'This position is part of our IMG-specific supervised practice program. Candidates will receive structured mentorship from an experienced supervisor throughout their provisional registration period.\n\nApplicants must hold or be eligible for provisional AHPRA registration and have completed (or be in the process of completing) the relevant AMC assessments.',
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.6),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: j.tags.map((t) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.border)),
                      child: Text(t, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                    )).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: j.expressedInterest ? null : () {
                        state.expressInterest(realIndex);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Interest expressed in ${j.title}'), backgroundColor: AppTheme.brandGreen),
                        );
                      },
                      style: j.expressedInterest
                          ? ElevatedButton.styleFrom(backgroundColor: AppTheme.brandGreenSurface, foregroundColor: AppTheme.brandGreen)
                          : null,
                      child: Text(j.expressedInterest ? '✓ Interest expressed' : 'Express interest'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const DisclaimerBar(
                    text: 'Employer listings are provided for navigational guidance. Always confirm position details and eligibility directly with the employer.',
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
