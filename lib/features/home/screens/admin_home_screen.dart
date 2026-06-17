import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/admin_provider.dart';
import '../../admin/widgets/admin_drawer.dart';
import '../../admin/widgets/kpi_card.dart';
import '../../shared/widgets/custom_app_bar.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);
    final isSmall = ScreenSize.isSmall(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Panel Admin',
        showBack: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notificaciones'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/ajustes'),
          ),
        ],
      ),
      drawer: const AdminDrawer(),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardStatsProvider),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(ScreenSize.horizontalPadding(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¡Bienvenido, ${user?.nombres ?? ''}!',
                style: AppTextStyles.titleBold(context),
              ),
              const SizedBox(height: 4),
              Text(
                'Panel de administración',
                style: AppTextStyles.bodyRegular(
                  context,
                  color: AppColors.textSecondary(context),
                ),
              ),
              SizedBox(height: isSmall ? 20 : 24),
              statsAsync.when(
                data: (stats) => _buildDashboard(context, stats, isSmall),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text('Error al cargar datos: $err'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, DashboardStats stats, bool isSmall) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resumen del sistema',
          style: AppTextStyles.subtitleSemiBold(context),
        ),
        const SizedBox(height: 14),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: isSmall ? 8 : 12,
          mainAxisSpacing: isSmall ? 8 : 12,
          childAspectRatio: 0.85,
          children: [
            KpiCard(
              label: 'USUARIOS',
              valor: stats.totalUsuarios,
              color: AppColors.primaryLight,
              icono: Icons.people_outline,
            ),
            KpiCard(
              label: 'TÉCNICOS',
              valor: stats.totalTecnicos,
              color: Colors.blue,
              icono: Icons.build_outlined,
              detalle: Column(
                children: [
                  _DetalleRow(
                    label: 'Sistemas',
                    valor: stats.tecnicosSistemas,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 4),
                  _DetalleRow(
                    label: 'Mantenimiento',
                    valor: stats.tecnicosMantenimiento,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 4),
                  _DetalleRow(
                    label: 'Internet',
                    valor: stats.tecnicosInternet,
                    color: Colors.blue,
                  ),
                ],
              ),
            ),
            KpiCard(
              label: 'PENDIENTES',
              valor: stats.pendientes,
              color: Colors.orange,
              icono: Icons.pending_actions,
            ),
            KpiCard(
              label: 'EN PROGRESO',
              valor: stats.enProgreso,
              color: Colors.amber.shade700,
              icono: Icons.play_circle_outline,
            ),
            KpiCard(
              label: 'RESUELTOS',
              valor: stats.resueltos,
              color: Colors.green,
              icono: Icons.check_circle_outline,
            ),
            KpiCard(
              label: 'URGENTES',
              valor: stats.urgentes,
              color: AppColors.urgenteLight,
              icono: Icons.warning_amber_outlined,
            ),
          ],
        ),
      ],
    );
  }
}

class _DetalleRow extends StatelessWidget {
  final String label;
  final int valor;
  final Color color;

  const _DetalleRow({
    required this.label,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.caption(context, color: color.withAlpha(200)),
        ),
        Text(
          '$valor',
          style: AppTextStyles.caption(context, color: color),
        ),
      ],
    );
  }
}
