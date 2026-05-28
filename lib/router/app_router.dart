import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../models/user.dart';
import '../features/onboarding/role_select_screen.dart';
import '../features/onboarding/location_permission_screen.dart';
import '../features/customer/customer_home_screen.dart';
import '../features/customer/category_screen.dart';
import '../features/customer/search_results_screen.dart';
import '../features/customer/professional_detail_screen.dart';
import '../features/customer/request_flow/instant_request_screen.dart';
import '../features/customer/request_flow/scheduled_request_screen.dart';
import '../features/customer/request_flow/request_tracking_screen.dart';
import '../features/customer/orders_screen.dart';
import '../features/professional/professional_home_screen.dart';
import '../features/professional/active_job_screen.dart';
import '../features/professional/schedule_screen.dart';
import '../features/professional/earnings_screen.dart';
import '../features/shared/chat_screen.dart';
import '../features/shared/profile_screen.dart';
import '../features/shared/notifications_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final role = authState.role;
      final locationGranted = authState.locationPermissionGranted;
      final path = state.matchedLocation;

      if (role == UserRole.none) {
        if (!path.startsWith('/onboarding')) return '/onboarding';
        return null;
      }
      if (!locationGranted) {
        if (path != '/location') return '/location';
        return null;
      }
      if (path == '/onboarding' || path == '/location') {
        return role == UserRole.customer ? '/customer' : '/professional';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const RoleSelectScreen(),
      ),
      GoRoute(
        path: '/location',
        builder: (_, __) => const LocationPermissionScreen(),
      ),

      // ── Customer shell ────────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => CustomerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer',
              builder: (_, __) => const CustomerHomeScreen(),
              routes: [
                GoRoute(
                  path: 'category/:id',
                  builder: (_, s) => CategoryScreen(categoryId: s.pathParameters['id']!),
                ),
                GoRoute(
                  path: 'search',
                  builder: (_, s) => SearchResultsScreen(
                    categoryId: s.uri.queryParameters['cat'] ?? '',
                    query: s.uri.queryParameters['q'] ?? '',
                  ),
                ),
                GoRoute(
                  path: 'professional/:id',
                  builder: (_, s) =>
                      ProfessionalDetailScreen(professionalId: s.pathParameters['id']!),
                ),
                GoRoute(
                  path: 'request/instant',
                  builder: (_, s) => InstantRequestScreen(
                    categoryId: s.uri.queryParameters['cat'] ?? '',
                    categoryName: s.uri.queryParameters['catName'] ?? '',
                  ),
                ),
                GoRoute(
                  path: 'request/scheduled',
                  builder: (_, s) => ScheduledRequestScreen(
                    categoryId: s.uri.queryParameters['cat'] ?? '',
                    categoryName: s.uri.queryParameters['catName'] ?? '',
                  ),
                ),
                GoRoute(
                  path: 'request/tracking',
                  builder: (_, __) => const RequestTrackingScreen(),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/orders',
              builder: (_, __) => const OrdersScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/messages',
              builder: (_, __) => const ChatListScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ]),
        ],
      ),

      // ── Professional shell ────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ProfessionalShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/professional',
              builder: (_, __) => const ProfessionalHomeScreen(),
              routes: [
                GoRoute(
                  path: 'active',
                  builder: (_, __) => const ActiveJobScreen(),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/professional/schedule',
              builder: (_, __) => const ScheduleScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/professional/earnings',
              builder: (_, __) => const EarningsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/professional/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ]),
        ],
      ),

      // ── Shared routes ─────────────────────────────────────────────────
      GoRoute(
        path: '/chat/:professionalId',
        builder: (_, s) => ChatScreen(
          professionalId: s.pathParameters['professionalId']!,
        ),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
    ],
  );
});

// ─── Customer bottom nav shell ──────────────────────────────────────────────

class CustomerShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const CustomerShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: shell.goBranch,
        backgroundColor: Colors.white,
        elevation: 0,
        indicatorColor: const Color(0xFF1E3A8A).withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Főoldal',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Rendelések',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Üzenetek',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// ─── Professional bottom nav shell ──────────────────────────────────────────

class ProfessionalShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const ProfessionalShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: shell.goBranch,
        backgroundColor: Colors.white,
        elevation: 0,
        indicatorColor: const Color(0xFF1E3A8A).withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Főoldal',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Naptár',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Bevételek',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// Placeholder for chat list screen
class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Üzenetek')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _chatTile(context, 'pro-001', 'Kovács Béla', 'Villanyszerelő',
              'https://picsum.photos/seed/7/300/300', 'Rendben, megvan a cím.', '10:33'),
          _chatTile(context, 'pro-002', 'Nagy Anna', 'Fodrász',
              'https://picsum.photos/seed/47/300/300', 'Pontban 10:00 szabad!', 'Tegnap'),
        ],
      ),
    );
  }

  Widget _chatTile(BuildContext context, String proId, String name,
      String role, String avatar, String lastMsg, String time) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      leading: CircleAvatar(
        backgroundImage: NetworkImage(avatar),
        radius: 26,
      ),
      title: Text(name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Text(lastMsg,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
      trailing: Text(time,
          style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
      onTap: () => context.push('/chat/$proId'),
    );
  }
}
