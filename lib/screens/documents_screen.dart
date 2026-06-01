import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _showAddDocSheet(context, state),
              icon: const Icon(Icons.upload_rounded, size: 16),
              label: const Text('Upload'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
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
                if (state.missingDocs > 0)
                  AlertBanner(
                    text: '${state.missingDocs} document${state.missingDocs > 1 ? "s" : ""} needed. Upload them to progress your pathway.',
                  ),
                if (state.missingDocs > 0) const SizedBox(height: 16),

                // Summary stats
                Row(
                  children: [
                    StatCard(label: 'Uploaded', value: '${state.uploadedDocs}', subtitle: 'of ${state.totalDocs} required'),
                    const SizedBox(width: 10),
                    StatCard(label: 'Verified', value: '${state.verifiedDocs}', subtitle: 'by AMC', valueColor: state.verifiedDocs > 0 ? AppTheme.brandGreen : null),
                    const SizedBox(width: 10),
                    StatCard(label: 'Missing', value: '${state.missingDocs}', subtitle: 'action needed', valueColor: state.missingDocs > 0 ? AppTheme.red : null),
                  ],
                ),
                const SizedBox(height: 16),

                _buildStageSection(context, 'Stage 2 — Skills Assessment', state.stage2Docs, state),
                const SizedBox(height: 16),
                _buildStageSection(context, 'Stage 3 — Networking', state.stage3Docs, state),
                const SizedBox(height: 16),
                _buildStageSection(context, 'Stage 4 — Preparation', state.stage4Docs, state),
                const SizedBox(height: 16),
                _buildStageSection(context, 'Stage 5 — Employment', state.stage5Docs, state),
                const SizedBox(height: 16),

                const DisclaimerBar(
                  text: 'Documents stored here are used for pathway tracking only. Formal verification is conducted by AMC and AHPRA. IMG Bridge does not assess clinical competence or registration eligibility.',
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

  Widget _buildStageSection(BuildContext context, String title, List<AppDocument> docs, AppState state) {
    return SectionCard(
      title: title,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: docs.asMap().entries.map((entry) {
          final i   = entry.key;
          final doc = entry.value;
          return _DocumentRow(doc: doc, isLast: i == docs.length - 1);
        }).toList(),
      ),
    );
  }

  void _showAddDocSheet(BuildContext context, AppState state) {
    final missing = state.documents.where((d) => d.status == DocStatus.missing).toList();
    if (missing.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All documents have been uploaded!'), backgroundColor: AppTheme.brandGreen),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (ctx, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            const Text('Upload document', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            const Text('Select a document to upload', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            ...missing.map((doc) => ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
              leading: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(color: AppTheme.redSurface, borderRadius: BorderRadius.circular(8)),
                alignment: Alignment.center,
                child: const Icon(Icons.description_outlined, size: 18, color: AppTheme.red),
              ),
              title: Text(doc.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
              subtitle: Text(doc.description, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              trailing: const Icon(Icons.upload_rounded, size: 18, color: AppTheme.brandGreen),
              onTap: () async {
                Navigator.pop(ctx);
                final confirmed = await showUploadSheet(context, doc.name);
                if (confirmed == true && context.mounted) {
                  context.read<AppState>().uploadDocument(doc.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${doc.name} uploaded — pending AMC review'),
                        backgroundColor: AppTheme.brandGreen,
                      ),
                    );
                  }
                }
              },
            )),
          ],
        ),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  final AppDocument doc;
  final bool isLast;
  const _DocumentRow({required this.doc, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    IconData iconData;
    Color iconBg, iconColor;
    BadgeStatus badgeStatus;

    switch (doc.status) {
      case DocStatus.verified:
        iconData = Icons.check_circle_rounded;
        iconBg = AppTheme.brandGreenSurface; iconColor = AppTheme.brandGreen;
        badgeStatus = BadgeStatus.verified;
        break;
      case DocStatus.pending:
        iconData = Icons.access_time_rounded;
        iconBg = AppTheme.amberSurface; iconColor = AppTheme.amber;
        badgeStatus = BadgeStatus.pending;
        break;
      case DocStatus.missing:
        iconData = Icons.description_outlined;
        iconBg = AppTheme.redSurface; iconColor = AppTheme.red;
        badgeStatus = BadgeStatus.missing;
        break;
    }

    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: doc.status == DocStatus.missing
              ? () async {
                  final confirmed = await showUploadSheet(context, doc.name);
                  if (confirmed == true && context.mounted) {
                    context.read<AppState>().uploadDocument(doc.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${doc.name} uploaded — pending AMC review'),
                          backgroundColor: AppTheme.brandGreen,
                        ),
                      );
                    }
                  }
                }
              : () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
                  alignment: Alignment.center,
                  child: Icon(iconData, size: 18, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                      Text(doc.description, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                      const SizedBox(height: 2),
                      Text(
                        doc.uploadedAt != null
                            ? (doc.status == DocStatus.pending ? 'Uploaded ${doc.uploadedAt} · Under AMC review' : 'Verified ${doc.uploadedAt}')
                            : 'Not yet uploaded',
                        style: const TextStyle(fontSize: 11, color: AppTheme.textTertiary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StatusBadge(badgeStatus),
                    if (doc.status == DocStatus.missing)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: GestureDetector(
                          onTap: () async {
                            final confirmed = await showUploadSheet(context, doc.name);
                            if (confirmed == true && context.mounted) {
                              context.read<AppState>().uploadDocument(doc.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${doc.name} uploaded — pending AMC review'), backgroundColor: AppTheme.brandGreen),
                                );
                              }
                            }
                          },
                          child: const Text('Upload', style: TextStyle(fontSize: 11, color: AppTheme.brandGreen, fontWeight: FontWeight.w600)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (!isLast) const Divider(height: 0),
      ],
    );
  }
}
