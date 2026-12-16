import 'package:go_router/go_router.dart';
import 'package:knowledge_vault_app/features/auth/screens/login_screen.dart';
import 'package:knowledge_vault_app/features/auth/screens/onBoarding_screen.dart';
import 'package:knowledge_vault_app/features/auth/screens/register_screen.dart';
import 'package:knowledge_vault_app/features/documents/screens/add_document_screen.dart';
import 'package:knowledge_vault_app/features/documents/screens/library_screen.dart';
import 'package:knowledge_vault_app/features/main/screens/home_screen.dart';
import 'package:knowledge_vault_app/features/search&chat/screens/ask_ai_screen.dart';
import 'package:knowledge_vault_app/shared/routes/routes.dart';

class RouteGenerator {
  static GoRouter generateRoute({
    bool showOnboarding = true,
    bool isLoggedIn = false,
  }) {
    return GoRouter(
      initialLocation: showOnboarding
          ? onBoarding
          : (isLoggedIn ? home : login),
      redirect: (context, state) {
        if (!showOnboarding && state.matchedLocation == onBoarding) {
          return isLoggedIn ? home : login;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: onBoarding,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: register,
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: home,
          builder: (context, state) {
            final userName = state.extra is String ? state.extra as String : null;
            return HomeScreen(userName: userName);
          },
        ),
        GoRoute(
          path: library,
          builder: (context, state) => const LibraryScreen(),
        ),
        GoRoute(
          path: askAi,
          builder: (context, state) {
            final query = state.extra is String ? state.extra as String : null;
            return AskAiScreen(initialQuery: query);
          },
        ),
        GoRoute(
          path: addDocument,
          builder: (context, state) => const AddDocumentScreen(),
        ),
      ],
    );
  }
}
