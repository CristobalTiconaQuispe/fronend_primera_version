import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/notification_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(notificationProvider.notifier).loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);
    final notifications = state.notifications;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Notificaciones',
        actions: [
          if (notifications.any((n) => !n.leida))
            TextButton(
              onPressed: () {
                ref.read(notificationProvider.notifier).markAllAsRead();
              },
              child: const Text('Leer todas'),
            ),
        ],
      ),
      body: state.loading && notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'Sin notificaciones',
                  subtitle: 'Las notificaciones aparecerán aquí',
                )
              : ListView.builder(
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notif = notifications[index];
                    return NotificationTile(
                      notificacion: notif,
                      onTap: () {
                        ref.read(notificationProvider.notifier).markAsRead(notif.id);
                        if (notif.ticketId != null) {
                          context.push('/ticket/${notif.ticketId}');
                        }
                      },
                    );
                  },
                ),
    );
  }
}
