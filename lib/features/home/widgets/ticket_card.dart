import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../data/models/ticket_model.dart';
import '../../ticket/widgets/estado_badge.dart';
import '../../ticket/widgets/urgente_badge.dart';

class TicketCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback onTap;

  const TicketCard({
    super.key,
    required this.ticket,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.symmetric(
          horizontal: ScreenSize.horizontalPadding(context),
          vertical: 6,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ticket.tipoProblemaNombre ?? 'Sin tipo',
                      style: AppTextStyles.subtitleSemiBold(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (ticket.esUrgente) const UrgenteBadge(),
                  const SizedBox(width: 8),
                  EstadoBadge(estadoId: ticket.estadoId),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ticket.descripcion,
                style: AppTextStyles.bodyRegular(context, color: Theme.of(context).colorScheme.onSurface.withAlpha(180)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (ticket.usuarioNombre != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.person_outline, size: 14, color: AppColors.iconInactive(context)),
                    const SizedBox(width: 4),
                    Text(
                      ticket.usuarioNombre!,
                      style: AppTextStyles.caption(context, color: AppColors.textSecondary(context)),
                    ),
                    if (ticket.usuarioCargo != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        '- ${ticket.usuarioCargo}',
                        style: AppTextStyles.caption(context, color: AppColors.textTertiary(context)),
                      ),
                    ],
                  ],
                ),
              ],
              if (ticket.ubicacionCompleta.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: AppColors.primaryLight),
                    const SizedBox(width: 4),
                    Text(
                      ticket.ubicacionCompleta,
                      style: AppTextStyles.caption(context, color: AppColors.primaryLight),
                    ),
                  ],
                ),
              ],
              if (ticket.tecnicoNombre != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.build_outlined, size: 14, color: AppColors.progresoLight),
                    const SizedBox(width: 4),
                    Text(
                      'Técnico: ${ticket.tecnicoNombre}',
                      style: AppTextStyles.caption(context, color: AppColors.progresoLight),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: AppColors.iconInactive(context)),
                  const SizedBox(width: 4),
                  Text(
                    '${ticket.createdAt.toLocal().day}/${ticket.createdAt.toLocal().month}/${ticket.createdAt.toLocal().year} ${ticket.createdAt.toLocal().hour.toString().padLeft(2, '0')}:${ticket.createdAt.toLocal().minute.toString().padLeft(2, '0')}',
                    style: AppTextStyles.caption(context, color: AppColors.textTertiary(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
