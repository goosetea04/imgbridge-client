import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';
import 'documents_screen.dart';

class PathwayScreen extends StatelessWidget {
  const PathwayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pct   = (state.overallProgress * 100).toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your pathway'),
        actions: [
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('Export'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(state.user!.pathway.label,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.3)),
                const SizedBox(height: 2),
                const Text('Estimated 18–24 months remaining',
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                const SizedBox(height: 16),

                // Progress
                SectionCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('Overall progress', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                          const Spacer(),
                          Text('$pct%', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.brandGreen)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: state.overallProgress,
                          minHeight: 8,
                          backgroundColor: AppTheme.surface,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.brandGreenLight),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Stage 1 complete', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                          Text('Stage 2 in progress', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                          Text('Stage 5', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Current stage checklist
                SectionCard(
                  title: 'Stage 2: Skills Assessment — checklist',
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    children: [
                      ...state.stage2Docs.asMap().entries.map((entry) {
                        final i   = entry.key;
                        final doc = entry.value;
                        final isLast = i == state.stage2Docs.length - 1;
                        BadgeStatus status;
                        switch (doc.status) {
                          case DocStatus.verified: status = BadgeStatus.verified; break;
                          case DocStatus.pending:  status = BadgeStatus.pending;  break;
                          case DocStatus.missing:  status = BadgeStatus.missing;  break;
                        }
                        return _ChecklistItem(label: doc.name, status: status, isLast: isLast);
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (state.missingDocs > 0)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentsScreen())),
                      icon: const Icon(Icons.upload_rounded, size: 18),
                      label: const Text('Upload missing documents'),
                    ),
                  ),
                const SizedBox(height: 16),

                // Upcoming stages
                SectionCard(
                  title: 'Coming up',
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: const [
                      _UpcomingStage(number: 3, name: 'Networking', desc: 'Find supervisors & employers in your target region'),
                      SizedBox(height: 10),
                      _UpcomingStage(number: 4, name: 'Preparation', desc: 'Work offer, visa application & relocation'),
                      SizedBox(height: 10),
                      _UpcomingStage(number: 5, name: 'Employment', desc: 'Supervised practice, CPD & orientation'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const DisclaimerBar(
                  text: 'Pathway guidance is for navigational purposes only. Always verify requirements directly with AMC and AHPRA before taking action.',
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          const CrisisFooter(),
        ],
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  final String label;
  final BadgeStatus status;
  final bool isLast;
  const _ChecklistItem({required this.label, required this.status, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    Color iconBg;
    Widget iconChild;
    switch (status) {
      case BadgeStatus.verified:
        iconBg = AppTheme.brandGreenSurface;
        iconChild = const Icon(Icons.check_rounded, size: 14, color: AppTheme.brandGreen);
        break;
      case BadgeStatus.pending:
        iconBg = AppTheme.amberSurface;
        iconChild = const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.amber);
        break;
      default:
        iconBg = AppTheme.redSurface;
        iconChild = const Icon(Icons.add_rounded, size: 14, color: AppTheme.red);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              Container(
                width: 24, height: 24,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: iconChild,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary))),
              const SizedBox(width: 8),
              StatusBadge(status),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 0),
      ],
    );
  }
}

class _UpcomingStage extends StatelessWidget {
  final int number;
  final String name;
  final String desc;
  const _UpcomingStage({required this.number, required this.name, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 28, height: 28,
            decoration: const BoxDecoration(color: AppTheme.border, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text('$number', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textTertiary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                Text(desc, style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
