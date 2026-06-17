import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/router/app_router.dart';
import 'providers/auth_provider.dart';
import 'core/services/socket_service.dart';
import 'providers/ticket_provider.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authProvider, (prev, next) {
      if (next.status == AuthStatus.authenticated && next.token != null) {
        final socketService = ref.read(socketServiceProvider);
        socketService.connect(next.token!);
        socketService.onTicketActualizado((data) {
          ref.read(ticketListProvider.notifier).loadTickets();
          if (data is Map && data['id'] is String) {
            ref.invalidate(ticketDetailProvider(data['id'] as String));
          }
        });
        socketService.onNuevoTicket((_) {
          ref.read(ticketListProvider.notifier).loadTickets();
        });
      } else if (next.status == AuthStatus.unauthenticated) {
        ref.read(socketServiceProvider).disconnect();
      }
    });

    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeValueProvider);

    return MaterialApp.router(
      title: 'Mesa de Ayuda',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
