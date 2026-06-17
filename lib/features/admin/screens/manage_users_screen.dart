import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/user_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../widgets/user_card.dart';

class ManageUsersScreen extends ConsumerStatefulWidget {
  final int? rolFiltroInicial;

  const ManageUsersScreen({super.key, this.rolFiltroInicial});

  @override
  ConsumerState<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends ConsumerState<ManageUsersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(userListProvider.notifier).loadUsuarios(
        rolId: widget.rolFiltroInicial ?? 3,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userListProvider);
    final users = userState.users;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Usuarios',
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await context.push('/admin/usuarios/crear');
              if (mounted) {
                ref.read(userListProvider.notifier).loadUsuarios(
                  rolId: widget.rolFiltroInicial ?? 3,
                );
              }
            },
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: userState.loading,
        child: userState.error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    userState.error!,
                    style: AppTextStyles.bodyRegular(
                      context,
                      color: AppColors.urgenteLight,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : users.isEmpty
                ? const EmptyState(
                    icon: Icons.people_outline,
                    title: 'No hay usuarios',
                  )
                : RefreshIndicator(
                    onRefresh: () => ref
                        .read(userListProvider.notifier)
                        .loadUsuarios(rolId: widget.rolFiltroInicial ?? 3),
                    child: ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final usuario = users[index];
                        return UserCard(
                          usuario: usuario,
                          onTap: () async {
                            await context.push(
                              '/admin/usuarios/editar/${usuario.id}',
                            );
                            if (mounted) {
                              ref.read(userListProvider.notifier).loadUsuarios(
                                rolId: widget.rolFiltroInicial ?? 3,
                              );
                            }
                          },
                          onDelete: () => _confirmarEliminar(usuario),
                        );
                      },
                    ),
                  ),
      ),
    );
  }

  void _confirmarEliminar(UserModel usuario) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desactivar usuario'),
        content: Text('¿Desactivar a ${usuario.nombres}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              ref.read(userListProvider.notifier).desactivarUsuario(usuario.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );
  }
}
