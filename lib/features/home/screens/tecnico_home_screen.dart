import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/tecnico_provider.dart';
import '../../admin/widgets/kpi_card.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../widgets/tecnico_drawer.dart';

class TecnicoHomeScreen extends ConsumerWidget {
  const TecnicoHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final statsAsync = ref.watch(tecnicoDashboardStatsProvider);
    final isSmall = ScreenSize.isSmall(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Mesa de Ayuda',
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
      drawer: const TecnicoDrawer(),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(tecnicoDashboardStatsProvider),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(ScreenSize.horizontalPadding(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¡Hola, ${user?.nombres ?? ''}!',
                style: AppTextStyles.titleBold(context),
              ),
              if (user?.especialidadNombre.isNotEmpty ?? false)
                Text(
                  'Técnico de ${user!.especialidadNombre}',
                  style: AppTextStyles.bodyRegular(
                    context,
                    color: AppColors.primaryLight,
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                'Resumen',
                style: AppTextStyles.subtitleSemiBold(context),
              ),
              const SizedBox(height: 14),
              statsAsync.when(
                data: (stats) => GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: isSmall ? 8 : 12,
                  mainAxisSpacing: isSmall ? 8 : 12,
                  childAspectRatio: 0.85,
                  children: [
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
                    KpiCard(
                      label: 'ASIGNADOS A MÍ',
                      valor: stats.asignadosAMi,
                      color: Colors.indigo,
                      icono: Icons.person_pin_outlined,
                    ),
                    KpiCard(
                      label: 'ATENDIDOS',
                      valor: stats.atendidos,
                      color: Colors.teal,
                      icono: Icons.task_alt_outlined,
                    ),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(
                  child: Text(
                    'Error al cargar estadísticas',
                    style: AppTextStyles.caption(
                      context,
                      color: AppColors.urgenteLight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
