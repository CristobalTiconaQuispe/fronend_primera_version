import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';

class UserForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nombresController;
  final TextEditingController? emailController;
  final TextEditingController? passwordController;
  final TextEditingController cargoController;
  final TextEditingController pisoController;
  final TextEditingController oficinaController;
  final int? rolId;
  final int? especialidadId;
  final void Function(int?)? onRolChanged;
  final void Function(int?)? onEspecialidadChanged;
  final VoidCallback onGuardar;
  final bool enviando;
  final bool esCreacion;

  const UserForm({
    super.key,
    required this.formKey,
    required this.nombresController,
    this.emailController,
    this.passwordController,
    required this.cargoController,
    required this.pisoController,
    required this.oficinaController,
    this.rolId,
    this.especialidadId,
    this.onRolChanged,
    this.onEspecialidadChanged,
    required this.onGuardar,
    required this.enviando,
    required this.esCreacion,
  });

  @override
  Widget build(BuildContext context) {
    final isSmall = ScreenSize.isSmall(context);

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: nombresController,
            decoration: const InputDecoration(
              labelText: 'Nombres completos',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) => v == null || v.trim().isEmpty ? 'Campo requerido' : null,
          ),
          SizedBox(height: isSmall ? 12 : 16),
          TextFormField(
            controller: cargoController,
            decoration: const InputDecoration(
              labelText: 'Cargo',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            validator: (v) => v == null || v.trim().isEmpty ? 'Campo requerido' : null,
          ),
          if (esCreacion) ...[
            SizedBox(height: isSmall ? 12 : 16),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Campo requerido';
                if (!v.contains('@')) return 'Correo inválido';
                return null;
              },
            ),
            SizedBox(height: isSmall ? 12 : 16),
            TextFormField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: Icon(Icons.lock_outlined),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Campo requerido';
                if (v.length < 6) return 'Mínimo 6 caracteres';
                return null;
              },
            ),
          ],
          SizedBox(height: isSmall ? 12 : 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: pisoController,
                  decoration: const InputDecoration(
                    labelText: 'Piso',
                    prefixIcon: Icon(Icons.stairs),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: oficinaController,
                  decoration: const InputDecoration(
                    labelText: 'Oficina',
                    prefixIcon: Icon(Icons.meeting_room_outlined),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                ),
              ),
            ],
          ),
          if (esCreacion && onRolChanged != null) ...[
            SizedBox(height: isSmall ? 12 : 16),
            DropdownButtonFormField<int>(
              initialValue: rolId,
              decoration: const InputDecoration(
                labelText: 'Rol',
                prefixIcon: Icon(Icons.admin_panel_settings_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Administrador')),
                DropdownMenuItem(value: 2, child: Text('Técnico')),
                DropdownMenuItem(value: 3, child: Text('Usuario')),
              ],
              onChanged: onRolChanged,
              validator: (v) => v == null ? 'Selecciona un rol' : null,
            ),
          ],
          if (esCreacion && rolId == 2 && onEspecialidadChanged != null) ...[
            SizedBox(height: isSmall ? 12 : 16),
            DropdownButtonFormField<int>(
              initialValue: especialidadId,
              decoration: const InputDecoration(
                labelText: 'Especialidad',
                prefixIcon: Icon(Icons.handyman_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Sistemas')),
                DropdownMenuItem(value: 2, child: Text('Mantenimiento de PC')),
                DropdownMenuItem(value: 3, child: Text('Internet')),
              ],
              onChanged: onEspecialidadChanged,
              validator: (v) => v == null ? 'Selecciona una especialidad' : null,
            ),
          ],
          SizedBox(height: isSmall ? 24 : 32),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: enviando ? null : onGuardar,
              child: enviando
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(
                      esCreacion ? 'Crear usuario' : 'Guardar cambios',
                      style: AppTextStyles.subtitleSemiBold(context),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
