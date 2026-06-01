import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ─── Avatar ───────────────────────────────────────────────────────────────────
class AvatarCircle extends StatelessWidget {
  final String initials;
  final Color bg;
  final Color fg;
  final double size;

  const AvatarCircle({
    super.key,
    required this.initials,
    required this.bg,
    required this.fg,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────
enum BadgeStatus { verified, pending, missing, active, upcoming, done }

class StatusBadge extends StatelessWidget {
  final BadgeStatus status;
  final String? customLabel;

  const StatusBadge(this.status, {super.key, this.customLabel});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    String label;
    switch (status) {
      case BadgeStatus.verified:
        bg = AppTheme.brandGreenSurface; fg = AppTheme.brandGreen; label = 'Verified'; break;
      case BadgeStatus.pending:
        bg = AppTheme.amberSurface; fg = AppTheme.amber; label = 'Pending'; break;
      case BadgeStatus.missing:
        bg = AppTheme.redSurface; fg = AppTheme.red; label = 'Missing'; break;
      case BadgeStatus.active:
        bg = AppTheme.brandGreenSurface; fg = AppTheme.brandGreen; label = 'In progress'; break;
      case BadgeStatus.upcoming:
        bg = AppTheme.surface; fg = AppTheme.textTertiary; label = 'Upcoming'; break;
      case BadgeStatus.done:
        bg = AppTheme.brandGreenSurface; fg = AppTheme.brandGreen; label = 'Done'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        customLabel ?? label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}

// ─── Content type chip ────────────────────────────────────────────────────────
enum ContentType { regulatory, employer, educational, community, organisation }

class ContentTypeChip extends StatelessWidget {
  final ContentType type;
  const ContentTypeChip(this.type, {super.key});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    String label;
    switch (type) {
      case ContentType.regulatory:    bg = AppTheme.blueSurface;         fg = AppTheme.blue;         label = 'Regulatory';    break;
      case ContentType.employer:      bg = AppTheme.brandGreenSurface;   fg = AppTheme.brandGreen;   label = 'Employer';      break;
      case ContentType.educational:   bg = AppTheme.purpleSurface;       fg = AppTheme.purple;       label = 'Educational';   break;
      case ContentType.community:     bg = AppTheme.amberSurface;        fg = AppTheme.amber;        label = 'Community';     break;
      case ContentType.organisation:  bg = AppTheme.surface;             fg = AppTheme.textSecondary;label = 'Organisation';  break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

// ─── Section Card ─────────────────────────────────────────────────────────────
class SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Widget? trailing;

  const SectionCard({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Text(title!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  if (trailing != null) ...[const Spacer(), trailing!],
                ],
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;

  const StatCard({super.key, required this.label, required this.value, this.subtitle, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: valueColor ?? AppTheme.textPrimary)),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(subtitle!, style: const TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Alert Banner ─────────────────────────────────────────────────────────────
class AlertBanner extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final Color borderColor;
  final IconData icon;

  const AlertBanner({
    super.key,
    required this.text,
    this.bg = AppTheme.amberSurface,
    this.fg = AppTheme.amber,
    this.borderColor = AppTheme.amberBorder,
    this.icon = Icons.warning_amber_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(fontSize: 13, color: fg, height: 1.45))),
        ],
      ),
    );
  }
}

// ─── Disclaimer Bar ───────────────────────────────────────────────────────────
class DisclaimerBar extends StatelessWidget {
  final String text;
  const DisclaimerBar({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 14, color: AppTheme.textTertiary),
          const SizedBox(width: 7),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 11, color: AppTheme.textTertiary, height: 1.5))),
        ],
      ),
    );
  }
}

// ─── Crisis Footer ────────────────────────────────────────────────────────────
class CrisisFooter extends StatelessWidget {
  const CrisisFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppTheme.cardBg,
        border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          const Icon(Icons.favorite_rounded, size: 12, color: AppTheme.coral),
          const Text('Need support?', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
          _link('Lifeline 13 11 14'),
          const Text(' · ', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
          _link('Drs4Drs'),
          const Text(' · ', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
          _link('beyondblue'),
        ],
      ),
    );
  }

  Widget _link(String label) => Text(
    label,
    style: const TextStyle(fontSize: 11, color: AppTheme.blue, decoration: TextDecoration.underline, decorationColor: AppTheme.blue),
  );
}

// ─── AI Badge ─────────────────────────────────────────────────────────────────
class AIBadge extends StatelessWidget {
  const AIBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: AppTheme.brandGreenSurface, borderRadius: BorderRadius.circular(20)),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_rounded, size: 11, color: AppTheme.brandGreen),
          SizedBox(width: 4),
          Text('AI-assisted · grounded in verified sources', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.brandGreen)),
        ],
      ),
    );
  }
}

// ─── Source Pill ──────────────────────────────────────────────────────────────
class SourcePill extends StatelessWidget {
  final String label;
  final IconData icon;
  const SourcePill({super.key, required this.label, this.icon = Icons.open_in_new_rounded});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppTheme.textTertiary),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

// ─── Pill filter chip ─────────────────────────────────────────────────────────
class FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const FilterPill({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.brandGreen : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.brandGreen : AppTheme.border),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: selected ? Colors.white : AppTheme.textSecondary),
        ),
      ),
    );
  }
}

// ─── Settings row ─────────────────────────────────────────────────────────────
class SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  const SettingsRow({super.key, required this.icon, required this.label, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.textSecondary),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary))),
            trailing ?? const Icon(Icons.chevron_right_rounded, size: 18, color: AppTheme.textTertiary),
          ],
        ),
      ),
    );
  }
}

// ─── Upload sheet helper ──────────────────────────────────────────────────────
Future<bool?> showUploadSheet(BuildContext context, String docName) {
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppTheme.cardBg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 20),
          Text('Upload document', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 4),
          Text(docName, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _UploadOptionTile(
                  icon: Icons.photo_library_outlined,
                  label: 'Photo Library',
                  onTap: () => Navigator.pop(context, true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _UploadOptionTile(
                  icon: Icons.folder_outlined,
                  label: 'Files',
                  onTap: () => Navigator.pop(context, true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _UploadOptionTile(
                  icon: Icons.camera_alt_outlined,
                  label: 'Camera',
                  onTap: () => Navigator.pop(context, true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const DisclaimerBar(text: 'Files are stored locally on this device only. No data is uploaded to any server in this demo version.'),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

class _UploadOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _UploadOptionTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border, width: 0.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: AppTheme.brandGreen),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}
