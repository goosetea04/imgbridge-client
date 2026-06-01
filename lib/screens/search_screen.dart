import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  bool _showResult = false;
  bool _loading    = false;
  bool _liked      = false;

  final _suggestions = const [
    'How long does the AMC Part 1 take to prepare for?',
    'What English language score do I need?',
    'What comes after the AMC Part 1?',
    'Can I work while waiting for AHPRA registration?',
    'What is the Competent Authority Pathway?',
    'How do I find a supervisor for supervised practice?',
    'What is the difference between AMC Part 1 and Part 2?',
  ];

  void _ask(String query) {
    if (query.trim().isEmpty) return;
    _ctrl.text = query;
    setState(() { _loading = true; _showResult = false; });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() { _loading = false; _showResult = true; });
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search & Ask')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Search bar
                Container(
                  decoration: BoxDecoration(color: AppTheme.cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      const Icon(Icons.search_rounded, color: AppTheme.textTertiary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                          decoration: const InputDecoration(
                            hintText: 'Ask anything about your pathway…',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                            fillColor: Colors.transparent,
                            filled: false,
                          ),
                          onSubmitted: _ask,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _ask(_ctrl.text),
                        child: Container(
                          margin: const EdgeInsets.all(6),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(color: AppTheme.brandGreen, borderRadius: BorderRadius.circular(8)),
                          child: const Text('Ask', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (_loading)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: AppTheme.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border, width: 0.5)),
                    child: const Column(
                      children: [
                        SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.brandGreen)),
                        SizedBox(height: 12),
                        Text('Searching verified sources…', style: TextStyle(fontSize: 13, color: AppTheme.textTertiary)),
                      ],
                    ),
                  ),

                if (_showResult) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border, width: 0.5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AIBadge(),
                        const SizedBox(height: 12),
                        const Text(
                          'To register for the AMC Part 1 (MCQ) examination, you will need to submit a completed application form, your primary medical qualification (original or certified copy), medical school transcripts, proof of English language proficiency (IELTS Academic or OET), a valid passport, and payment of the application fee.\n\n'
                          'Confirm your medical school is on the AMC recognised list. Timeline from application to sitting is typically 3–6 months depending on available exam dates and document processing times.',
                          style: TextStyle(fontSize: 13, color: AppTheme.textPrimary, height: 1.6),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _ActionChip(
                              icon: _liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              label: 'Helpful',
                              active: _liked,
                              color: _liked ? AppTheme.coral : AppTheme.textSecondary,
                              onTap: () => setState(() => _liked = !_liked),
                            ),
                            _ActionChip(icon: Icons.person_outline_rounded, label: 'Get human review', onTap: () {}),
                            _ActionChip(icon: Icons.visibility_outlined, label: 'Sources', onTap: () {}),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: const [
                            SourcePill(label: 'AMC.org.au — Application Guide'),
                            SourcePill(label: 'AHPRA — Standard Pathway'),
                            SourcePill(icon: Icons.verified_rounded, label: 'Verified May 2026'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const DisclaimerBar(
                    text: 'This information is for navigational guidance only and does not constitute formal regulatory, legal, clinical, or migration advice. Always confirm requirements directly with AMC, AHPRA, or your relevant college.',
                  ),
                  const SizedBox(height: 16),
                ],

                SectionCard(
                  title: _showResult ? 'Suggested follow-up questions' : 'Common questions',
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: _suggestions.map((q) => _SuggestionTile(question: q, onTap: () => _ask(q))).toList(),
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

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Color color;

  const _ActionChip({required this.icon, required this.label, required this.onTap, this.active = false, this.color = AppTheme.textSecondary});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppTheme.brandGreenSurface : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: active ? AppTheme.brandGreen : color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, color: active ? AppTheme.brandGreen : AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final String question;
  final VoidCallback onTap;
  const _SuggestionTile({required this.question, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(child: Text(question, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary))),
            const Icon(Icons.arrow_forward_rounded, size: 16, color: AppTheme.textTertiary),
          ],
        ),
      ),
    );
  }
}
