import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/ticket_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../home/widgets/ticket_card.dart';

class MyTicketsScreen extends ConsumerStatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  ConsumerState<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends ConsumerState<MyTicketsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(ticketListProvider.notifier).loadTickets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ticketState = ref.watch(ticketListProvider);
    final tickets = ticketState.tickets;

    return Scaffold(
      appBar: CustomAppBar(title: 'Mis Tickets'),
      body: LoadingOverlay(
        isLoading: ticketState.loading,
        child: tickets.isEmpty
            ? EmptyState(
                icon: Icons.assignment_outlined,
                title: 'No tienes tickets',
                subtitle: 'Los tickets que crees aparecerán aquí',
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Tienes ${tickets.length} ticket${tickets.length == 1 ? '' : 's'}',
                      style: AppTextStyles.bodyRegular(context, color: AppColors.textSecondary(context)),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: tickets.length,
                      itemBuilder: (context, index) {
                        final ticket = tickets[index];
                        return TicketCard(
                          ticket: ticket,
                          onTap: () => context.push('/ticket/${ticket.id}'),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

