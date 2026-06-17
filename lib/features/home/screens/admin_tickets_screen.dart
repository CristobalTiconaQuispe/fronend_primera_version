import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../providers/ticket_provider.dart';
import '../../shared/models/filtro_item.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../widgets/ticket_card.dart';

const _filtros = [
  FiltroItem(label: 'Todos'),
  FiltroItem(label: 'Pendientes', value: 1),
  FiltroItem(label: 'En Progreso', value: 2),
  FiltroItem(label: 'Resueltos', value: 3),
  FiltroItem(label: 'Urgentes', value: true),
];

class AdminTicketsScreen extends ConsumerStatefulWidget {
  const AdminTicketsScreen({super.key});

  @override
  ConsumerState<AdminTicketsScreen> createState() =>
      _AdminTicketsScreenState();
}

class _AdminTicketsScreenState extends ConsumerState<AdminTicketsScreen> {
  int _filtroIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(_cargar);
  }

  void _cargar() {
    final f = _filtros[_filtroIndex];
    if (f.value == true) {
      ref.read(ticketListProvider.notifier).loadUrgentes();
    } else {
      ref.read(ticketListProvider.notifier).loadTickets(
        estadoId: f.value as int?,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketState = ref.watch(ticketListProvider);
    final tickets = ticketState.tickets;
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Tickets',
        showBack: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargar,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: ScreenSize.horizontalPadding(context),
              right: ScreenSize.horizontalPadding(context),
              top: ScreenSize.horizontalPadding(context),
              bottom: 8,
            ),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filtros.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final f = _filtros[index];
                  final activo = _filtroIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _filtroIndex = index);
                      _cargar();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: activo
                            ? AppColors.primaryLight
                            : AppColors.primaryLight.withAlpha(25),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.primaryLight,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          f.label,
                          style: AppTextStyles.labelMedium(
                            context,
                            color: activo
                                ? Colors.white
                                : AppColors.primaryLight,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: ticketState.loading
                ? const Center(child: CircularProgressIndicator())
                : ticketState.error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            ticketState.error!,
                            style: AppTextStyles.bodyRegular(
                              context,
                              color: AppColors.urgenteLight,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : tickets.isEmpty
                        ? const EmptyState(
                            icon: Icons.assignment_outlined,
                            title: 'No hay tickets',
                          )
                        : RefreshIndicator(
                            onRefresh: () async => _cargar(),
                            child: ListView.builder(
                              itemCount: tickets.length,
                              itemBuilder: (context, index) {
                                final ticket = tickets[index];
                                return TicketCard(
                                  ticket: ticket,
                                  onTap: () {
                                    context.push('/ticket/${ticket.id}');
                                  },
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
