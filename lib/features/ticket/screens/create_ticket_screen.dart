import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../providers/categoria_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../data/repositories/ticket_repository.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../widgets/problema_selector.dart';

class CreateTicketScreen extends ConsumerStatefulWidget {
  final int categoriaId;

  const CreateTicketScreen({super.key, required this.categoriaId});

  @override
  ConsumerState<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends ConsumerState<CreateTicketScreen> {
  int? _tipoProblemaId;
  final _descripcionController = TextEditingController();
  bool _esUrgente = false;
  bool _enviando = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _enviarTicket() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tipoProblemaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un tipo de problema')),
      );
      return;
    }

    setState(() => _enviando = true);

    try {
      final repository = ref.read(ticketRepositoryProvider);
      await repository.crearTicket(
        categoriaId: widget.categoriaId,
        tipoProblemaId: _tipoProblemaId!,
        descripcion: _descripcionController.text.trim(),
        prioridadId: _esUrgente ? 2 : 1,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ticket creado con éxito'),
            backgroundColor: AppColors.resueltoLight,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Error al crear el ticket'),
            backgroundColor: AppColors.urgenteLight,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriasAsync = ref.watch(categoriasProvider);
    final user = ref.watch(currentUserProvider);
    final isSmall = ScreenSize.isSmall(context);

    return Scaffold(
      appBar: CustomAppBar(title: 'Crear Ticket'),
      body: categoriasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (categorias) {
          if (categorias.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.category_outlined, size: 48, color: AppColors.textSecondary(context)),
                  const SizedBox(height: 12),
                  Text('No hay categorías disponibles', style: AppTextStyles.bodyRegular(context)),
                ],
              ),
            );
          }

          final categoria = categorias.firstWhere(
            (c) => c.id == widget.categoriaId,
            orElse: () => categorias.first,
          );

          return SingleChildScrollView(
            padding: EdgeInsets.all(ScreenSize.horizontalPadding(context)),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withAlpha(15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.primaryLight,
                          size: isSmall ? 18 : 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${user?.nombres ?? ''} - ${user?.cargo ?? ''}\n${user?.ubicacionCompleta ?? ''}',
                            style: AppTextStyles.caption(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmall ? 16 : 24),
                  ProblemaSelector(
                    tiposProblema: categoria.tiposProblema,
                    selectedId: _tipoProblemaId,
                    onChanged: (id) => setState(() => _tipoProblemaId = id),
                  ),
                  SizedBox(height: isSmall ? 16 : 24),
                  TextFormField(
                    controller: _descripcionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Describe tu problema',
                      hintText: 'Ej: Desde ayer no puedo entrar al sistema...',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Describe tu problema';
                      return null;
                    },
                  ),
                  SizedBox(height: isSmall ? 16 : 20),
                  Row(
                    children: [
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: Checkbox(
                          value: _esUrgente,
                          onChanged: (v) => setState(() => _esUrgente = v ?? false),
                          activeColor: AppColors.urgenteLight,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Es urgente',
                          style: AppTextStyles.bodyRegular(context),
                        ),
                      ),
                      if (_esUrgente)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.urgenteLight.withAlpha(25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'URGENTE',
                            style: AppTextStyles.caption(context, color: AppColors.urgenteLight),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: isSmall ? 24 : 32),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _enviando ? null : _enviarTicket,
                      child: _enviando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              'Enviar ticket',
                              style: AppTextStyles.subtitleSemiBold(context),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
