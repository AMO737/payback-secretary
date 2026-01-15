import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/supabase_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/friends/presentation/friend_list_screen.dart';
import 'features/friends/presentation/friend_detail_screen.dart';
import 'features/friends/screens/add_friend_screen.dart'; // Keep old path for now
import 'features/transactions/screens/transaction_list_screen.dart';
import 'features/transactions/presentation/add_transaction_screen.dart';
import 'features/transactions/presentation/transaction_detail_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'models/transaction.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConstants.supabaseUrl,
    anonKey: SupabaseConstants.supabaseAnonKey,
  );

  runApp(
    const ProviderScope(
      child: PaybackSecretaryApp(),
    ),
  );
}

class PaybackSecretaryApp extends ConsumerWidget {
  const PaybackSecretaryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: '貸しメモ君',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authStateAsync = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      // オンボーディング確認
      final hasSeenOnboarding = await OnboardingScreen.hasSeenOnboarding();
      if (!hasSeenOnboarding && state.matchedLocation != '/onboarding') {
        return '/onboarding';
      }

      final isLoggedIn = authStateAsync.value != null;
      final isLoginRoute = state.matchedLocation == '/login';
      final isOnboardingRoute = state.matchedLocation == '/onboarding';

      if (!hasSeenOnboarding && !isOnboardingRoute) {
        return '/onboarding';
      }

      if (!isLoggedIn && !isLoginRoute && !isOnboardingRoute) {
        return '/login';
      }
      if (isLoggedIn && isLoginRoute) {
        return '/';
      }
      return null;
    },
    refreshListenable: GoRouterRefreshStream(authStateAsync.stream),
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionListScreen(),
      ),
      GoRoute(
        path: '/transactions/add',
        builder: (context, state) => const AddTransactionScreen(),
      ),
      GoRoute(
        path: '/friends',
        builder: (context, state) => const FriendListScreen(),
      ),
      GoRoute(
        path: '/friends/add',
        builder: (context, state) => const AddFriendScreen(),
      ),
      GoRoute(
        path: '/friends/:friendId',
        builder: (context, state) {
          final friendId = state.pathParameters['friendId']!;
          return FriendDetailScreen(friendId: friendId);
        },
      ),
      GoRoute(
        path: '/transactions/:transactionId',
        builder: (context, state) {
          final transaction = state.extra as Transaction;
          return TransactionDetailScreen(transaction: transaction);
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
