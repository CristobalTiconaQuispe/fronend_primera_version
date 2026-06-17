import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/home/screens/user_home_screen.dart';
import '../../features/home/screens/tecnico_home_screen.dart';
import '../../features/home/screens/admin_home_screen.dart';
import '../../features/ticket/screens/create_ticket_screen.dart';
import '../../features/ticket/screens/ticket_detail_screen.dart';
import '../../features/ticket/screens/my_tickets_screen.dart';
import '../../features/admin/screens/manage_users_screen.dart';
import '../../features/admin/screens/manage_tecnicos_screen.dart';
import '../../features/admin/screens/create_user_screen.dart';
import '../../features/admin/screens/edit_user_screen.dart';
import '../../features/home/screens/admin_tickets_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/admin/screens/reportes_screen.dart';
import '../../features/admin/screens/reporte_preview_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) {
        final rolId = authState.user?.rolId;
        switch (rolId) {
          case 1:
            return '/admin';
          case 2:
            return '/tecnico';
          default:
            return '/usuario';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/usuario',
        builder: (context, state) => const UserHomeScreen(),
      ),
      GoRoute(
        path: '/usuario/crear-ticket/:categoriaId',
        builder: (context, state) => CreateTicketScreen(
          categoriaId: int.parse(state.pathParameters['categoriaId']!),
        ),
      ),
      GoRoute(
        path: '/usuario/mis-tickets',
        builder: (context, state) => const MyTicketsScreen(),
      ),
      GoRoute(
        path: '/tecnico',
        builder: (context, state) => const TecnicoHomeScreen(),
      ),
      GoRoute(
        path: '/tecnico/tickets',
        builder: (context, state) => const AdminTicketsScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: '/admin/usuarios',
        builder: (context, state) => const ManageUsersScreen(rolFiltroInicial: 3),
      ),
      GoRoute(
        path: '/admin/tecnicos',
        builder: (context, state) => const ManageTecnicosScreen(),
      ),
      GoRoute(
        path: '/admin/tickets',
        builder: (context, state) => const AdminTicketsScreen(),
      ),
      GoRoute(
        path: '/admin/usuarios/crear',
        builder: (context, state) => const CreateUserScreen(),
      ),
      GoRoute(
        path: '/admin/usuarios/editar/:userId',
        builder: (context, state) => EditUserScreen(
          userId: state.pathParameters['userId']!,
        ),
      ),
      GoRoute(
        path: '/ticket/:id',
        builder: (context, state) => TicketDetailScreen(
          ticketId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/notificaciones',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/admin/reportes',
        builder: (context, state) => const ReportesScreen(),
      ),
      GoRoute(
        path: '/admin/reportes/preview',
        builder: (context, state) => ReportePreviewScreen(
          pdfBytes: state.extra as Uint8List,
        ),
      ),
      GoRoute(
        path: '/ajustes',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
