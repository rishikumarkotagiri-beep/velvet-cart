import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/app_state.dart';
import 'theme/velvet_theme.dart';
import 'widgets/velvet_components.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.init();
  runApp(VelvetCartApp(state: state));
}

class VelvetCartApp extends StatefulWidget {
  final AppState state;

  const VelvetCartApp({super.key, required this.state});

  @override
  State<VelvetCartApp> createState() => _VelvetCartAppState();
}

class _VelvetCartAppState extends State<VelvetCartApp> {
  bool _unlockedPin = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final palette = widget.state.palette;
        Widget home;
        if (!widget.state.seenOnboarding) {
          home = OnboardingScreen(
            palette: palette,
            onComplete: () => widget.state.completeOnboarding(),
          );
        } else if (!widget.state.isAuthenticated) {
          _unlockedPin = false;
          home = AuthScreen(state: widget.state);
        } else if ((widget.state.currentUser?.pinEnabled ?? false) &&
            !_unlockedPin) {
          home = _PinLockGate(
            palette: palette,
            expectedPin: widget.state.currentUser?.pinCode ?? '2026',
            onUnlock: () => setState(() => _unlockedPin = true),
          );
        } else {
          home = MainShell(state: widget.state);
        }

        return MaterialApp(
          title: 'VelvetCart',
          debugShowCheckedModeBanner: false,
          theme: VelvetTheme.buildTheme(palette),
          home: home,
        );
      },
    );
  }
}

class _PinLockGate extends StatefulWidget {
  final VelvetPalette palette;
  final String expectedPin;
  final VoidCallback onUnlock;

  const _PinLockGate({
    required this.palette,
    required this.expectedPin,
    required this.onUnlock,
  });

  @override
  State<_PinLockGate> createState() => _PinLockGateState();
}

class _PinLockGateState extends State<_PinLockGate> {
  final _pinCtrl = TextEditingController();
  String? _err;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: p.subtleGradient),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: VelvetCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_rounded, size: 42, color: p.primary),
                  const SizedBox(height: 10),
                  Text(
                    'Enter VelvetCart PIN',
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Default PIN: ${widget.expectedPin}',
                    style: TextStyle(fontSize: 12, color: p.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _pinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: '••••',
                      errorText: _err,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: VelvetGradientButton(
                      label: 'Unlock Boutique',
                      palette: p,
                      onPressed: () {
                        if (_pinCtrl.text.trim() == widget.expectedPin) {
                          widget.onUnlock();
                        } else {
                          setState(() => _err = 'Incorrect PIN');
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
