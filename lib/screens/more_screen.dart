import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';
import 'documents_screen.dart';
import 'jobs_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user  = state.user!;

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Profile card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      AvatarCircle(initials: user.initials, bg: AppTheme.brandGreenLight, fg: Colors.white, size: 52),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                            const SizedBox(height: 2),
                            Text(user.email, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(color: AppTheme.brandGreenSurface, borderRadius: BorderRadius.circular(20)),
                              child: Text(user.pathway.label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandGreen)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Grid tiles
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.55,
                  children: [
                    _MoreTile(
                      icon: Icons.folder_outlined,
                      label: 'Documents',
                      color: AppTheme.brandGreen,
                      bg: AppTheme.brandGreenSurface,
                      badge: state.missingDocs > 0 ? '${state.missingDocs}' : null,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentsScreen())),
                    ),
                    _MoreTile(
                      icon: Icons.work_outline_rounded,
                      label: 'Jobs & Employers',
                      color: AppTheme.blue,
                      bg: AppTheme.blueSurface,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JobsScreen())),
                    ),
                    _MoreTile(
                      icon: Icons.shield_outlined,
                      label: 'Trust & Safety',
                      color: AppTheme.purple,
                      bg: AppTheme.purpleSurface,
                    ),
                    _MoreTile(
                      icon: Icons.bar_chart_rounded,
                      label: 'My Progress',
                      color: AppTheme.amber,
                      bg: AppTheme.amberSurface,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Settings list
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border, width: 0.5),
                  ),
                  child: Column(
                    children: [
                      SettingsRow(icon: Icons.person_outline_rounded, label: 'My profile', onTap: () {}),
                      const Divider(height: 0),
                      SettingsRow(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () {}),
                      const Divider(height: 0),
                      SettingsRow(icon: Icons.lock_outline_rounded, label: 'Privacy & data', onTap: () {}),
                      const Divider(height: 0),
                      SettingsRow(icon: Icons.help_outline_rounded, label: 'Help & support', onTap: () {}),
                      const Divider(height: 0),
                      SettingsRow(icon: Icons.info_outline_rounded, label: 'About IMG Bridge', onTap: () {}),
                      const Divider(height: 0),
                      SettingsRow(
                        icon: Icons.logout_rounded,
                        label: 'Sign out',
                        onTap: () => _confirmLogout(context),
                        trailing: const Icon(Icons.chevron_right_rounded, size: 18, color: AppTheme.red),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const DisclaimerBar(
                  text: 'IMG Bridge provides navigational guidance only. Information on this platform does not constitute formal regulatory, legal, clinical, or migration advice. Terms of Use v1.2.',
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

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign out', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        content: const Text('Are you sure you want to sign out?', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: AppTheme.textSecondary),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AppState>().logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.red),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final String? badge;
  final VoidCallback? onTap;

  const _MoreTile({required this.icon, required this.label, required this.color, required this.bg, this.badge, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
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
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                  alignment: Alignment.center,
                  child: Icon(icon, color: color, size: 20),
                ),
                if (badge != null) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: AppTheme.redSurface, borderRadius: BorderRadius.circular(10)),
                    child: Text(badge!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.red)),
                  ),
                ],
              ],
            ),
            const Spacer(),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
          ],
        ),
      ),
    );
  }
}
