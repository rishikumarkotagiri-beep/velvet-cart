import 'package:material_ui/material_ui.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/app_state.dart';
import 'theme/velvet_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.init();
  runApp(VelvetCartApp(state: state));
}

class VelvetCartApp extends StatelessWidget {
  final AppState state;

  const VelvetCartApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final palette = state.palette;
        Widget home;
        if (!state.seenOnboarding) {
          home = OnboardingScreen(
            palette: palette,
            onComplete: () => state.completeOnboarding(),
          );
        } else if (!state.isAuthenticated) {
          home = AuthScreen(state: state);
        } else {
          home = MainShell(state: state);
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
