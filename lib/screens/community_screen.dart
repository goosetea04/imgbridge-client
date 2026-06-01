import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/shared_widgets.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_rounded, size: 20), onPressed: () {}, tooltip: 'New post'),
        ],
        bottom: TabBar(
          controller: _tab,
          labelColor: AppTheme.brandGreen,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.brandGreen,
          indicatorWeight: 2,
          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [Tab(text: 'Feed'), Tab(text: 'Connections'), Tab(text: 'Mentors')],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: const [_FeedTab(), _ConnectionsTab(), _MentorsTab()],
            ),
          ),
          const CrisisFooter(),
        ],
      ),
    );
  }
}

// ── Feed ──────────────────────────────────────────────────────────────────────
class _FeedTab extends StatelessWidget {
  const _FeedTab();

  static const _avatarColors = [
    (AppTheme.brandGreenSurface, AppTheme.brandGreen),
    (AppTheme.purpleSurface,     AppTheme.purple),
    (AppTheme.blueSurface,       AppTheme.blue),
    (AppTheme.amberSurface,      AppTheme.amber),
  ];

  @override
  Widget build(BuildContext context) {
    final posts = context.watch<AppState>().posts;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: posts.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        if (i == posts.length) return const SizedBox(height: 68);
        final p = posts[i];
        final colors = _avatarColors[i % _avatarColors.length];
        return _PostCard(post: p, avatarBg: colors.$1, avatarFg: colors.$2);
      },
    );
  }
}

class _PostCard extends StatelessWidget {
  final CommunityPost post;
  final Color avatarBg;
  final Color avatarFg;
  const _PostCard({required this.post, required this.avatarBg, required this.avatarFg});

  @override
  Widget build(BuildContext context) {
    return Container(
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
              AvatarCircle(initials: post.initials, bg: avatarBg, fg: avatarFg),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(post.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                        if (post.badge != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(color: AppTheme.brandGreenSurface, borderRadius: BorderRadius.circular(10)),
                            child: Text(post.badge!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.brandGreen)),
                          ),
                        ],
                      ],
                    ),
                    Text(post.meta, style: const TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz_rounded, size: 18, color: AppTheme.textTertiary),
                onSelected: (_) {},
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'report', child: Text('Report post')),
                  PopupMenuItem(value: 'block',  child: Text('Block user')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(post.body, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, height: 1.55)),
          const SizedBox(height: 12),
          Row(
            children: [
              GestureDetector(
                onTap: () => context.read<AppState>().toggleLike(post.id),
                child: Row(
                  children: [
                    Icon(
                      post.likedByMe ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      size: 18,
                      color: post.likedByMe ? AppTheme.coral : AppTheme.textTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text('${post.likes}', style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () {},
                child: Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline_rounded, size: 17, color: AppTheme.textTertiary),
                    const SizedBox(width: 4),
                    Text('${post.comments}', style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {},
                child: const Icon(Icons.share_outlined, size: 17, color: AppTheme.textTertiary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Connections ───────────────────────────────────────────────────────────────
class _ConnectionsTab extends StatefulWidget {
  const _ConnectionsTab();

  @override
  State<_ConnectionsTab> createState() => _ConnectionsTabState();
}

class _ConnectionsTabState extends State<_ConnectionsTab> {
  final _filters = ['All peers', 'My pathway', 'My specialty', 'My stage'];
  int _selectedFilter = 0;

  static const _peerColors = [
    (AppTheme.brandGreenSurface, AppTheme.brandGreen),
    (AppTheme.purpleSurface,     AppTheme.purple),
    (AppTheme.amberSurface,      AppTheme.amber),
    (AppTheme.blueSurface,       AppTheme.blue),
    (AppTheme.redSurface,        AppTheme.red),
  ];

  @override
  Widget build(BuildContext context) {
    final peers = context.watch<AppState>().peers;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => FilterPill(
              label: _filters[i],
              selected: _selectedFilter == i,
              onTap: () => setState(() => _selectedFilter = i),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Suggested connections',
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: peers.asMap().entries.map((entry) {
              final i = entry.key;
              final p = entry.value;
              final colors = _peerColors[i % _peerColors.length];
              return _PeerRow(index: i, peer: p, avatarBg: colors.$1, avatarFg: colors.$2);
            }).toList(),
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

class _PeerRow extends StatelessWidget {
  final int index;
  final PeerUser peer;
  final Color avatarBg;
  final Color avatarFg;
  const _PeerRow({required this.index, required this.peer, required this.avatarBg, required this.avatarFg});

  @override
  Widget build(BuildContext context) {
    final connected = peer.connectionStatus == ConnectionStatus.connected;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          AvatarCircle(initials: peer.initials, bg: avatarBg, fg: avatarFg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(peer.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                Text(peer.detail, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => context.read<AppState>().toggleConnection(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: connected ? AppTheme.brandGreenSurface : Colors.transparent,
                border: Border.all(color: connected ? AppTheme.brandGreen : AppTheme.borderStrong),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                connected ? 'Connected' : 'Connect',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: connected ? AppTheme.brandGreen : AppTheme.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Mentors ───────────────────────────────────────────────────────────────────
class _MentorsTab extends StatelessWidget {
  const _MentorsTab();

  @override
  Widget build(BuildContext context) {
    final mentors = context.watch<AppState>().mentors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: 'Available mentors',
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: mentors.asMap().entries.expand((entry) {
              final i = entry.key;
              final m = entry.value;
              return [
                if (i > 0) const Divider(height: 24),
                _MentorCard(index: i, mentor: m),
              ];
            }).toList(),
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

class _MentorCard extends StatelessWidget {
  final int index;
  final Mentor mentor;
  const _MentorCard({required this.index, required this.mentor});

  @override
  Widget build(BuildContext context) {
    final requested = mentor.requestStatus == MentorRequestStatus.requested;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AvatarCircle(initials: mentor.initials, bg: AppTheme.blueSurface, fg: AppTheme.blue, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(mentor.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: AppTheme.brandGreenSurface, borderRadius: BorderRadius.circular(10)),
                    child: const Text('Mentor', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.brandGreen)),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text('${mentor.specialty} · ${mentor.location}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              const SizedBox(height: 3),
              Text(mentor.detail, style: const TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: requested ? null : () => context.read<AppState>().requestMentorship(index),
                style: requested
                    ? ElevatedButton.styleFrom(backgroundColor: AppTheme.brandGreenSurface, foregroundColor: AppTheme.brandGreen)
                    : null,
                child: Text(requested ? '✓ Request sent' : 'Request mentorship'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
