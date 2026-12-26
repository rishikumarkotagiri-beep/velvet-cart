import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/app_state.dart';
import '../services/auth_service.dart';
import '../theme/velvet_theme.dart';
import '../widgets/velvet_components.dart';

class AuthScreen extends StatefulWidget {
  final AppState state;

  const AuthScreen({super.key, required this.state});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscure = true;
  bool _loading = false;
  String? _errorMsg;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController(text: AuthService.demoEmail);
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController(text: AuthService.demoPassword);

  String _selectedVibe = 'Soft Glam & Chic';
  String _selectedAvatar = '🌸';

  final List<String> _vibes = const [
    'Soft Glam & Chic',
    'Clean Girl Aesthetic',
    'Ethnic Royalty',
    'Street Luxe',
  ];

  final List<String> _avatars = const ['🌸', '🎀', '💄', '🦋', '👑', '✨'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    final res = _isLogin
        ? await widget.state.signIn(_emailCtrl.text, _passwordCtrl.text)
        : await widget.state.signUp(
            name: _nameCtrl.text,
            email: _emailCtrl.text,
            password: _passwordCtrl.text,
            phone: _phoneCtrl.text,
            styleVibe: _selectedVibe,
            avatarEmoji: _selectedAvatar,
          );

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (!res.success) {
        _errorMsg = res.error ?? 'Authentication failed.';
      }
    });
  }

  Future<void> _demoLogin() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });
    final res = await widget.state.signInDemo();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (!res.success) _errorMsg = res.error;
    });
  }

  void _showForgotPasswordSheet() {
    final emailCtrl = TextEditingController(text: _emailCtrl.text);
    final newPassCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            22, 22, 22, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reset VelvetCart Password',
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter your registered email and set a fresh password.',
              style: TextStyle(
                color: widget.state.palette.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password (6+ chars)',
                prefixIcon: Icon(Icons.lock_reset_rounded),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: VelvetGradientButton(
                label: 'Update Password',
                palette: widget.state.palette,
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final res = await widget.state
                      .resetPassword(emailCtrl.text, newPassCtrl.text);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(res.success
                          ? 'Password updated! Sign in with your new password.'
                          : (res.error ?? 'Unable to reset password.')),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.palette;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: p.subtleGradient,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: p.heroGradient),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: p.primary.withValues(alpha: 0.28),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          width: 78,
                          height: 78,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'VelvetCart',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your Chic Smart Shopping & Dupe Assistant',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    VelvetCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Segmented Login / Sign Up Switch
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: p.softTint.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _SegmentPill(
                                    label: 'Sign In',
                                    active: _isLogin,
                                    palette: p,
                                    onTap: () => setState(() {
                                      _isLogin = true;
                                      _errorMsg = null;
                                    }),
                                  ),
                                ),
                                Expanded(
                                  child: _SegmentPill(
                                    label: 'Create Account',
                                    active: !_isLogin,
                                    palette: p,
                                    onTap: () => setState(() {
                                      _isLogin = false;
                                      _errorMsg = null;
                                      if (_emailCtrl.text ==
                                          AuthService.demoEmail) {
                                        _emailCtrl.clear();
                                        _passwordCtrl.clear();
                                      }
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (!_isLogin) ...[
                            TextField(
                              controller: _nameCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                hintText: 'e.g. Riya Kapoor',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Phone Number (Optional)',
                                hintText: '+91 98xxx xxxxx',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              hintText: 'you@example.com',
                              prefixIcon: Icon(Icons.mail_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passwordCtrl,
                            obscureText: _obscure,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(_obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                          ),
                          if (!_isLogin) ...[
                            const SizedBox(height: 14),
                            Text(
                              'Pick Your Avatar & Style Vibe',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: _avatars
                                  .map(
                                    (av) => GestureDetector(
                                      onTap: () =>
                                          setState(() => _selectedAvatar = av),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: _selectedAvatar == av
                                              ? p.primary.withValues(alpha: 0.16)
                                              : p.softTint.withValues(alpha: 0.4),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: _selectedAvatar == av
                                                ? p.primary
                                                : Colors.transparent,
                                          ),
                                        ),
                                        child: Text(av,
                                            style:
                                                const TextStyle(fontSize: 20)),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _vibes
                                  .map(
                                    (v) => ChoiceChip(
                                      label: Text(v),
                                      selected: _selectedVibe == v,
                                      selectedColor: p.primary,
                                      labelStyle: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: _selectedVibe == v
                                            ? Colors.white
                                            : p.textPrimary,
                                      ),
                                      onSelected: (_) =>
                                          setState(() => _selectedVibe = v),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (_isLogin)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _showForgotPasswordSheet,
                                child: Text(
                                  'Forgot password?',
                                  style: TextStyle(
                                    color: p.primaryDark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                          else
                            const SizedBox(height: 14),
                          if (_errorMsg != null) ...[
                            Container(
                              padding: const EdgeInsets.all(10),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: p.danger.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                _errorMsg!,
                                style: TextStyle(
                                  color: p.danger,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          VelvetGradientButton(
                            label: _isLogin
                                ? 'Sign In to VelvetCart'
                                : 'Create My Boutique Account',
                            icon: _isLogin
                                ? Icons.login_rounded
                                : Icons.auto_awesome,
                            palette: p,
                            loading: _loading,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: p.primaryDark,
                              side: BorderSide(color: p.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            onPressed: _loading ? null : _demoLogin,
                            icon: const Text('🌸', style: TextStyle(fontSize: 16)),
                            label: const Text(
                              'Instant 1-Tap Demo (Ananya Sharma)',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Demo Credentials pre-filled • Secured with Salted SHA-256 Auth',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  final String label;
  final bool active;
  final VelvetPalette palette;
  final VoidCallback onTap;

  const _SegmentPill({
    required this.label,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: palette.primary.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: active ? palette.primaryDark : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
