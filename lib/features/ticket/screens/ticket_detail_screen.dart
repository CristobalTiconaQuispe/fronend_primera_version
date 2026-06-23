import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/ticket_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/ticket_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../widgets/estado_badge.dart';
import '../widgets/urgente_badge.dart';
import '../widgets/ubicacion_tile.dart';

class TicketDetailScreen extends ConsumerWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketAsync = ref.watch(ticketDetailProvider(ticketId));
    final user = ref.watch(currentUserProvider);
    final isSmall = ScreenSize.isSmall(context);

    return Scaffold(
      appBar: CustomAppBar(title: 'Detalle del Ticket'),
      body: ticketAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (ticket) => _buildDetail(context, ref, ticket, user, isSmall),
      ),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    WidgetRef ref,
    TicketModel ticket,
    UserModel? user,
    bool isSmall,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(ScreenSize.horizontalPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (ticket.esUrgente) ...[
                const UrgenteBadge(),
                const SizedBox(width: 10),
              ],
              EstadoBadge(estadoId: ticket.estadoId),
            ],
          ),
          SizedBox(height: isSmall ? 12 : 16),
          Text(
            ticket.tipoProblemaNombre ?? 'Sin tipo',
            style: AppTextStyles.titleBold(context),
          ),
          SizedBox(height: isSmall ? 8 : 12),
          Text(
            ticket.descripcion,
            style: AppTextStyles.bodyRegular(context, color: Theme.of(context).colorScheme.onSurface.withAlpha(180)),
          ),
          SizedBox(height: isSmall ? 12 : 16),
          if (ticket.ubicacionCompleta.isNotEmpty) ...[
            UbicacionTile(
              piso: ticket.usuarioPiso ?? '',
              oficina: ticket.usuarioOficina ?? '',
            ),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Información', style: AppTextStyles.subtitleSemiBold(context)),
                const SizedBox(height: 10),
                _InfoRow(label: 'Categoría', value: ticket.categoriaNombre ?? ''),
                _InfoRow(label: 'Tipo', value: ticket.tipoProblemaNombre ?? ''),
                _InfoRow(label: 'Estado', value: ticket.estadoNombre),
                _InfoRow(label: 'Usuario', value: ticket.usuarioNombre ?? ''),
                if (ticket.usuarioCargo != null)
                  _InfoRow(label: 'Cargo', value: ticket.usuarioCargo!),
                if (ticket.tecnicoNombre != null)
                  _InfoRow(label: 'Técnico', value: ticket.tecnicoNombre!),
                _InfoRow(
                  label: 'Creado',
                  value: '${ticket.createdAt.toLocal().day}/${ticket.createdAt.toLocal().month}/${ticket.createdAt.toLocal().year} ${ticket.createdAt.toLocal().hour.toString().padLeft(2, '0')}:${ticket.createdAt.toLocal().minute.toString().padLeft(2, '0')}',
                ),
              ],
            ),
          ),
          if (user?.rolId == 2 || user?.rolId == 1) ...[
            SizedBox(height: isSmall ? 16 : 20),
            _buildEstadoActions(context, ref, ticket, user),
          ],
        ],
      ),
    );
  }

  Widget _buildEstadoActions(
    BuildContext context,
    WidgetRef ref,
    TicketModel ticket,
    dynamic user,
  ) {
    final esAdmin = user?.rolId == 1;
    final esTecnicoAsignado = ticket.tecnicoId == user?.id;

    if (ticket.estadoId == 3) {
      if (esAdmin) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ticket resuelto', style: AppTextStyles.subtitleSemiBold(context)),
            const SizedBox(height: 10),
            _ActionButton(
              icon: Icons.refresh,
              label: 'Reabrir ticket',
              color: AppColors.urgenteLight,
              onTap: () => _cambiarEstado(context, ref, ticket.id, 2),
            ),
          ],
        );
      }
      return const SizedBox.shrink();
    }

    if (ticket.estadoId == 1) {
      if (esAdmin) {
        return _buildAccionColumna(context, ref, ticket, 'Iniciar progreso',
            Icons.sync, AppColors.progresoLight, 2);
      }
      if (ticket.tecnicoId == null) {
        return _buildAccionColumna(context, ref, ticket, 'Iniciar progreso',
            Icons.sync, AppColors.progresoLight, 2);
      }
      return _buildInfoColumna(
        context,
        'Ticket asignado a ${ticket.tecnicoNombre ?? 'otro técnico'}',
      );
    }

    if (ticket.estadoId == 2) {
      if (esAdmin) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cambiar estado', style: AppTextStyles.subtitleSemiBold(context)),
            const SizedBox(height: 10),
            _ActionButton(
              icon: Icons.undo,
              label: 'Volver a Pendiente',
              color: AppColors.urgenteLight,
              onTap: () => _confirmarVolverPendiente(context, ref, ticket.id),
            ),
          ],
        );
      }
      if (esTecnicoAsignado) {
        return _buildAccionColumna(context, ref, ticket,
            'Marcar como resuelto', Icons.check_circle, AppColors.resueltoLight, 3);
      }
      return _buildInfoColumna(
        context,
        'En progreso por ${ticket.tecnicoNombre ?? 'otro técnico'}',
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildAccionColumna(
    BuildContext context,
    WidgetRef ref,
    TicketModel ticket,
    String label,
    IconData icon,
    Color color,
    int estadoId,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cambiar estado', style: AppTextStyles.subtitleSemiBold(context)),
        const SizedBox(height: 10),
        _ActionButton(
          icon: icon,
          label: label,
          color: color,
          onTap: () => _cambiarEstado(context, ref, ticket.id, estadoId),
        ),
      ],
    );
  }

  Widget _buildInfoColumna(BuildContext context, String texto) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.urgenteLight.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: AppTextStyles.bodyRegular(context, color: AppColors.textSecondary(context)),
      ),
    );
  }

  Future<void> _confirmarVolverPendiente(
    BuildContext context,
    WidgetRef ref,
    String ticketId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Estás seguro?'),
        content: const Text(
          'El ticket volverá a estado Pendiente para que otros técnicos puedan asignarlo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await _cambiarEstado(context, ref, ticketId, 1);
    }
  }

  Future<void> _cambiarEstado(
    BuildContext context,
    WidgetRef ref,
    String ticketId,
    int estadoId,
  ) async {
    try {
      await ref.read(ticketListProvider.notifier).cambiarEstado(ticketId, estadoId);
      if (context.mounted) {
        ref.invalidate(ticketDetailProvider(ticketId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Estado actualizado a ${AppConstants.estadosTicket[estadoId] ?? 'Desconocido'}'),
            backgroundColor: AppColors.resueltoLight,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (context.mounted) {
        String mensaje = 'Error al cambiar estado';
        if (e is DioException && e.response?.data is Map) {
          mensaje = (e.response!.data as Map)['mensaje'] as String? ?? mensaje;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensaje),
            backgroundColor: AppColors.urgenteLight,
          ),
        );
      }
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: AppTextStyles.caption(context, color: AppColors.textSecondary(context)),
            ),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.bodyRegular(context)),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}
