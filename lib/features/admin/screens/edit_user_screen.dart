import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/user_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../widgets/user_form.dart';

class EditUserScreen extends ConsumerStatefulWidget {
  final String userId;

  const EditUserScreen({super.key, required this.userId});

  @override
  ConsumerState<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends ConsumerState<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombresController = TextEditingController();
  final _cargoController = TextEditingController();
  final _pisoController = TextEditingController();
  final _oficinaController = TextEditingController();
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  void _cargarDatos() {
    final users = ref.read(userListProvider).users;
    final usuario = users.firstWhere((u) => u.id == widget.userId);
    _nombresController.text = usuario.nombres;
    _cargoController.text = usuario.cargo;
    _pisoController.text = usuario.piso;
    _oficinaController.text = usuario.oficina;
  }

  @override
  void dispose() {
    _nombresController.dispose();
    _cargoController.dispose();
    _pisoController.dispose();
    _oficinaController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref.read(userListProvider.notifier).editarUsuario(
            widget.userId,
            nombres: _nombresController.text.trim(),
            cargo: _cargoController.text.trim(),
            piso: _pisoController.text.trim(),
            oficina: _oficinaController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario actualizado'), backgroundColor: AppColors.resueltoLight),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al actualizar'), backgroundColor: AppColors.urgenteLight),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Editar Usuario'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: UserForm(
          formKey: _formKey,
          nombresController: _nombresController,
          cargoController: _cargoController,
          pisoController: _pisoController,
          oficinaController: _oficinaController,
          onGuardar: _guardar,
          enviando: _enviando,
          esCreacion: false,
        ),
      ),
    );
  }
}
