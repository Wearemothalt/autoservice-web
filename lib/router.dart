import 'package:go_router/go_router.dart';

import 'models/app_user.dart';
import 'models/list_query.dart';
import 'screens/appointments_screen.dart';
import 'screens/forbidden_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/register_screen.dart';
import 'screens/simple_lists.dart';
import 'state/auth_notifier.dart';

GoRouter buildRouter(AuthNotifier auth) {
  return GoRouter(
    refreshListenable: auth,
    initialLocation: '/',
    redirect: (context, state) {
      final loggedIn = auth.isAuthenticated;
      final path = state.matchedLocation;
      final isPublic = path == '/login' || path == '/register';
      if (!loggedIn && !isPublic) {
        return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
      }
      if (loggedIn && isPublic) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, s) => LoginScreen(from: s.uri.queryParameters['from']),
      ),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/orders',
        builder: (_, s) => OrdersScreen(
          initialQuery: ListQuery.fromQueryParameters(s.uri.queryParameters),
        ),
        routes: [
          GoRoute(
            path: 'new',
            redirect: (_, __) =>
                auth.isAnyRole([Role.mechanic, Role.manager])
                    ? null
                    : '/forbidden',
            builder: (_, __) => const OrderDetailScreen(id: 'new'),
          ),
          GoRoute(
            path: ':id',
            builder: (_, s) =>
                OrderDetailScreen(id: s.pathParameters['id'] ?? ''),
          ),
        ],
      ),
      GoRoute(
        path: '/appointments',
        redirect: (_, __) => auth.isRole(Role.client) ? null : '/forbidden',
        builder: (_, __) => const AppointmentsScreen(),
      ),
      GoRoute(path: '/vehicles', builder: (_, __) => const VehiclesScreen()),
      GoRoute(
        path: '/catalog',
        redirect: (_, __) => auth.isRole(Role.mechanic) ? null : '/forbidden',
        builder: (_, __) => const CatalogScreen(),
      ),
      GoRoute(
        path: '/customers',
        redirect: (_, __) => auth.isRole(Role.manager) ? null : '/forbidden',
        builder: (_, __) => const CustomersScreen(),
      ),
      GoRoute(
        path: '/mechanics',
        redirect: (_, __) => auth.isRole(Role.manager) ? null : '/forbidden',
        builder: (_, __) => const MechanicsScreen(),
      ),
      GoRoute(
        path: '/bays',
        redirect: (_, __) => auth.isRole(Role.manager) ? null : '/forbidden',
        builder: (_, __) => const BaysScreen(),
      ),
      GoRoute(
        path: '/report',
        redirect: (_, __) => auth.isRole(Role.manager) ? null : '/forbidden',
        builder: (_, __) => const ReportScreen(),
      ),
      GoRoute(path: '/forbidden', builder: (_, __) => const ForbiddenScreen()),
    ],
    errorBuilder: (_, __) => const ForbiddenScreen(),
  );
}