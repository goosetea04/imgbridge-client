import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user  = state.user!;
    final pct   = (state.overallProgress * 100).toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(color: AppTheme.brandGreen, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.alt_route_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('IMG Bridge'),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(icon: const Icon(Icons.notifications_outlined, color: AppTheme.textSecondary), onPressed: () {}),
              Positioned(
                top: 10, right: 10,
                child: Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: AppTheme.coral, shape: BoxShape.circle, border: Border.all(color: AppTheme.cardBg, width: 1.5)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {},
              child: AvatarCircle(initials: user.initials, bg: AppTheme.brandGreenLight, fg: Colors.white, size: 34),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Welcome, ${user.name}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.4)),
                const SizedBox(height: 2),
                Text('${user.pathway.label} · ${user.specialty} · Qualification: ${user.qualificationCountry}',
                    style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                const SizedBox(height: 16),

                if (state.missingDocs > 0)
                  AlertBanner(
                    text: '${state.missingDocs} document${state.missingDocs > 1 ? "s" : ""} needed for Stage ${state.currentStage}. Upload them to progress your pathway.',
                  ),
                if (state.missingDocs > 0) const SizedBox(height: 16),

                // Stats row
                Row(
                  children: [
                    StatCard(label: 'Pathway progress', value: '$pct%', subtitle: 'Stage ${state.currentStage} of 5'),
                    const SizedBox(width: 10),
                    StatCard(label: 'Documents', value: '${state.uploadedDocs} / ${state.totalDocs}', subtitle: '${state.missingDocs} missing'),
                    const SizedBox(width: 10),
                    StatCard(label: 'Connections', value: '${state.connectionCount}', subtitle: 'peers connected'),
                  ],
                ),
                const SizedBox(height: 16),

                // Progress bar card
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
                          Text('Current', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                          Text('Stage 5', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Pathway stages
                SectionCard(
                  title: 'Pathway stages',
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      _StageRow(number: 1, name: 'Exploration',       desc: 'Profile setup & pathway identified',       isDone: true),
                      const SizedBox(height: 8),
                      _StageRow(number: 2, name: 'Skills Assessment', desc: 'AMC application & documentation',           isCurrent: state.currentStage == 2),
                      const SizedBox(height: 8),
                      _StageRow(number: 3, name: 'Networking',        desc: 'Find supervisors & employers',              isCurrent: state.currentStage == 3),
                      const SizedBox(height: 8),
                      _StageRow(number: 4, name: 'Preparation',       desc: 'Work offer, visa & relocation',             isCurrent: state.currentStage == 4),
                      const SizedBox(height: 8),
                      _StageRow(number: 5, name: 'Employment',        desc: 'Supervised practice & orientation',         isCurrent: state.currentStage == 5),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Recommended
                SectionCard(
                  title: 'Recommended for you',
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      _ContentItem(type: ContentType.regulatory, title: 'AMC Part 1 MCQ — what to expect',          meta: 'AHPRA · Updated May 2026'),
                      const Divider(height: 16),
                      _ContentItem(type: ContentType.community,  title: 'Tips from IMGs who passed Part 1 recently', meta: '34 responses · Active now'),
                      const Divider(height: 16),
                      _ContentItem(type: ContentType.employer,   title: 'Cardiology supervised positions — QLD',      meta: 'Gold Coast HHS · 3 roles'),
                    ],
                  ),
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

class _StageRow extends StatelessWidget {
  final int number;
  final String name;
  final String desc;
  final bool isDone;
  final bool isCurrent;

  const _StageRow({required this.number, required this.name, required this.desc, this.isDone = false, this.isCurrent = false});

  @override
  Widget build(BuildContext context) {
    Color dotBg;
    Widget dotChild;
    BadgeStatus badge;
    String badgeLabel;

    if (isDone) {
      dotBg = AppTheme.brandGreenSurface;
      dotChild = const Icon(Icons.check_rounded, size: 14, color: AppTheme.brandGreen);
      badge = BadgeStatus.done; badgeLabel = 'Done';
    } else if (isCurrent) {
      dotBg = AppTheme.brandGreen;
      dotChild = Text('$number', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white));
      badge = BadgeStatus.active; badgeLabel = 'In progress';
    } else {
      dotBg = AppTheme.surface;
      dotChild = Text('$number', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textTertiary));
      badge = BadgeStatus.upcoming; badgeLabel = 'Upcoming';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: isCurrent ? AppTheme.brandGreenSubtle : AppTheme.border, width: isCurrent ? 1 : 0.5),
        borderRadius: BorderRadius.circular(10),
        color: isCurrent ? AppTheme.brandGreenSurface.withOpacity(0.4) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(color: dotBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: dotChild,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                Text(desc, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          StatusBadge(badge, customLabel: badgeLabel),
        ],
      ),
    );
  }
}

class _ContentItem extends StatelessWidget {
  final ContentType type;
  final String title;
  final String meta;
  const _ContentItem({required this.type, required this.title, required this.meta});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ContentTypeChip(type),
                  const SizedBox(height: 5),
                  Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text(meta, style: const TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppTheme.textTertiary, size: 18),
          ],
        ),
      ),
    );
  }
}
