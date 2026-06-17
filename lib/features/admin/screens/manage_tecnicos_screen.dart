import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/user_provider.dart';
import '../../shared/models/filtro_item.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../widgets/user_card.dart';

const _filtros = [
  FiltroItem(label: 'Todos'),
  FiltroItem(label: 'Administradores', value: 1),
  FiltroItem(label: 'Técnicos', value: 2),
  FiltroItem(label: 'Sistemas', value: (2, 1)),
  FiltroItem(label: 'Mantenimiento', value: (2, 2)),
  FiltroItem(label: 'Internet', value: (2, 3)),
];

class ManageTecnicosScreen extends ConsumerStatefulWidget {
  const ManageTecnicosScreen({super.key});

  @override
  ConsumerState<ManageTecnicosScreen> createState() =>
      _ManageTecnicosScreenState();
}

class _ManageTecnicosScreenState extends ConsumerState<ManageTecnicosScreen> {
  int _filtroIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(_cargar);
  }

  void _cargar() {
    final f = _filtros[_filtroIndex];
    final v = f.value;
    int? rolId;
    int? especialidadId;
    if (v is int) {
      rolId = v;
    } else if (v is (int, int)) {
      rolId = v.$1;
      especialidadId = v.$2;
    }
    ref.read(userListProvider.notifier).loadUsuarios(
      rolId: rolId,
      especialidadId: especialidadId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userListProvider);
    final allUsers = userState.users;
    final users = _filtroIndex == 0
        ? allUsers.where((u) => u.rolId == 1 || u.rolId == 2).toList()
        : allUsers;
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Gestión de Técnicos',
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await context.push('/admin/usuarios/crear');
              if (mounted) _cargar();
            },
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: userState.loading,
        child: Column(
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
                          title: 'No hay técnicos',
                        )
                      : RefreshIndicator(
                          onRefresh: () async => _cargar(),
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
                                  if (mounted) _cargar();
                                },
                                onDelete: () =>
                                    _confirmarEliminar(usuario),
                              );
                            },
                          ),
                        ),
            ),
          ],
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
