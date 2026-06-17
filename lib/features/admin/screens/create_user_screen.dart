import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/screen_size.dart';
import '../../../providers/user_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../widgets/user_form.dart';

class CreateUserScreen extends ConsumerStatefulWidget {
  const CreateUserScreen({super.key});

  @override
  ConsumerState<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends ConsumerState<CreateUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombresController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _cargoController = TextEditingController();
  final _pisoController = TextEditingController();
  final _oficinaController = TextEditingController();
  int _rolId = 3;
  int? _especialidadId;
  bool _enviando = false;

  @override
  void dispose() {
    _nombresController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _cargoController.dispose();
    _pisoController.dispose();
    _oficinaController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref.read(userListProvider.notifier).crearUsuario(
            nombres: _nombresController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            cargo: _cargoController.text.trim(),
            piso: _pisoController.text.trim(),
            oficina: _oficinaController.text.trim(),
            rolId: _rolId,
            especialidadId: _rolId == 2 ? _especialidadId : null,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario creado con éxito'), backgroundColor: AppColors.resueltoLight),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al crear usuario'), backgroundColor: AppColors.urgenteLight),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Crear Usuario'),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(ScreenSize.horizontalPadding(context)),
        child: UserForm(
          formKey: _formKey,
          nombresController: _nombresController,
          emailController: _emailController,
          passwordController: _passwordController,
          cargoController: _cargoController,
          pisoController: _pisoController,
          oficinaController: _oficinaController,
          rolId: _rolId,
          especialidadId: _especialidadId,
          onRolChanged: (v) => setState(() => _rolId = v!),
          onEspecialidadChanged: (v) => setState(() => _especialidadId = v),
          onGuardar: _guardar,
          enviando: _enviando,
          esCreacion: true,
        ),
      ),
    );
  }
}
