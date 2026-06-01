import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class SignupScreen extends StatefulWidget {
  final VoidCallback onGoLogin;
  const SignupScreen({super.key, required this.onGoLogin});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  int _step = 1;

  // Step 1
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _step1Key     = GlobalKey<FormState>();
  bool _obscure       = true;

  // Step 2
  PathwayType _pathway       = PathwayType.standard;
  final _specialtyCtrl       = TextEditingController();
  String _qualification      = 'India';
  final _step2Key            = GlobalKey<FormState>();

  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _specialtyCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step == 1) {
      if (!_step1Key.currentState!.validate()) return;
      setState(() => _step = 2);
    } else {
      if (!_step2Key.currentState!.validate()) return;
      _submit();
    }
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    context.read<AppState>().register(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      pathway: _pathway,
      specialty: _specialtyCtrl.text.trim().isEmpty ? 'General Practitioner' : _specialtyCtrl.text.trim(),
      qualificationCountry: _qualification,
    );
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (_step > 1)
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, size: 22, color: AppTheme.textPrimary),
                          onPressed: () => setState(() => _step = 1),
                          padding: EdgeInsets.zero,
                        )
                      else
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(color: AppTheme.brandGreen, borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.alt_route_rounded, color: Colors.white, size: 22),
                        ),
                      const SizedBox(width: 10),
                      const Text('IMG Bridge', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Step indicator
                  Row(
                    children: [
                      _StepDot(number: 1, active: _step == 1, done: _step > 1),
                      const SizedBox(width: 8),
                      const Text('Account', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      Expanded(child: Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 12), color: AppTheme.border)),
                      _StepDot(number: 2, active: _step == 2, done: false),
                      const SizedBox(width: 8),
                      const Text('Pathway', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _step == 1 ? _buildStep1() : _buildStep2(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Form(
      key: _step1Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Create your account', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.4)),
          const SizedBox(height: 4),
          const Text('Start your Australian medical registration journey', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppTheme.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.border, width: 0.5)),
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Full name', hintText: 'Dr. Jane Smith'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your full name' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Email address', hintText: 'you@example.com'),
                  validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _nextStep(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: '••••••••',
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20, color: AppTheme.textTertiary),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6) ? 'Password must be at least 6 characters' : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    child: const Text('Continue →'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Already have an account?', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
              TextButton(
                onPressed: widget.onGoLogin,
                style: TextButton.styleFrom(foregroundColor: AppTheme.brandGreen, padding: const EdgeInsets.only(left: 6)),
                child: const Text('Sign in', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    const pathwayOptions = [
      (PathwayType.standard,            'Standard Pathway (AMC)'),
      (PathwayType.competentAuthority,  'Competent Authority Pathway'),
      (PathwayType.specialist,          'Specialist Pathway'),
      (PathwayType.expeditedSpecialist, 'Expedited Specialist Pathway'),
    ];

    const qualificationOptions = [
      'India', 'Pakistan', 'Philippines', 'United Kingdom', 'Ireland',
      'Canada', 'United States', 'Nigeria', 'Sri Lanka', 'Bangladesh', 'Other',
    ];

    return Form(
      key: _step2Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your pathway', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.4)),
          const SizedBox(height: 4),
          const Text('Help us personalise your experience', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppTheme.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.border, width: 0.5)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Registration pathway', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                const SizedBox(height: 8),
                ...pathwayOptions.map((option) {
                  final selected = _pathway == option.$1;
                  return GestureDetector(
                    onTap: () => setState(() => _pathway = option.$1),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.brandGreenSurface : AppTheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selected ? AppTheme.brandGreen : AppTheme.border, width: selected ? 1.5 : 0.5),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text(option.$2, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: selected ? AppTheme.brandGreen : AppTheme.textPrimary))),
                          if (selected) const Icon(Icons.check_circle_rounded, size: 18, color: AppTheme.brandGreen),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _specialtyCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Medical specialty', hintText: 'e.g. Cardiologist, GP, Internist'),
                ),
                const SizedBox(height: 14),
                const Text('Country of medical qualification', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: AppTheme.cardBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _qualification,
                      isExpanded: true,
                      style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                      onChanged: (v) => setState(() => _qualification = v!),
                      items: qualificationOptions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _nextStep,
                    child: _loading
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Create account'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final int number;
  final bool active;
  final bool done;
  const _StepDot({required this.number, required this.active, required this.done});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active || done ? AppTheme.brandGreen : AppTheme.surface,
        border: Border.all(color: active || done ? AppTheme.brandGreen : AppTheme.border, width: 1.5),
      ),
      alignment: Alignment.center,
      child: done
          ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
          : Text('$number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: active ? Colors.white : AppTheme.textTertiary)),
    );
  }
}
