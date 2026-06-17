import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/drawer_item.dart';

class TecnicoDrawer extends ConsumerWidget {
  const TecnicoDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final location = GoRouterState.of(context).matchedLocation;

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primaryLight),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Text(
                      (user?.nombres ?? 'T').substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1565C0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user?.nombres ?? 'Técnico',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Técnico de ${user?.especialidadNombre ?? ''}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Inicio',
                  route: '/tecnico',
                  isSelected: location == '/tecnico',
                ),
                DrawerItem(
                  icon: Icons.assignment_outlined,
                  label: 'Todos los Tickets',
                  route: '/tecnico/tickets',
                  isSelected: location == '/tecnico/tickets',
                ),
                DrawerItem(
                  icon: Icons.notifications_outlined,
                  label: 'Notificaciones',
                  route: '/notificaciones',
                  isSelected: location == '/notificaciones',
                ),
                DrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Ajustes',
                  route: '/ajustes',
                  isSelected: location == '/ajustes',
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: ListTile(
              leading: Icon(Icons.logout, color: AppColors.urgenteLight),
              title: Text(
                'Cerrar Sesión',
                style: AppTextStyles.bodyRegular(
                  context,
                  color: AppColors.urgenteLight,
                ),
              ),
              onTap: () {
                ref.read(authProvider.notifier).logout();
                context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}

