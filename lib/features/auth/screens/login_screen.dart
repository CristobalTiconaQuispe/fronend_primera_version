import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/enable_biometric_dialog.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isSmall = ScreenSize.isSmall(context);
    final biometricEnabled = ref.watch(biometricEnabledProvider).valueOrNull ?? false;

    ref.listen(authProvider, (prev, next) async {
      if (next.status == AuthStatus.biometricPrompt) {
        await showEnableBiometricDialog(context, ref);
        if (context.mounted) {
          ref.invalidate(biometricEnabledProvider);
          ref.read(authProvider.notifier).completeLogin();
        }
        return;
      }
      if (next.status == AuthStatus.authenticated && context.mounted) {
        final rolId = next.user?.rolId;
        switch (rolId) {
          case 1:
            context.go('/admin');
            break;
          case 2:
            context.go('/tecnico');
            break;
          default:
            context.go('/usuario');
        }
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(ScreenSize.horizontalPadding(context)),
          child: Column(
            children: [
              SizedBox(height: ScreenSize.height(context) * 0.1),
              Icon(
                Icons.support_agent,
                size: ScreenSize.isSmall(context) ? 64 : 80,
                color: AppColors.primaryLight,
              ),
              SizedBox(height: isSmall ? 12 : 20),
              Text(
                'Mesa de Ayuda',
                style: AppTextStyles.titleBold(context, color: AppColors.primaryLight),
              ),
              SizedBox(height: isSmall ? 4 : 8),
              Text(
                'Inicia sesión para continuar',
                style: AppTextStyles.bodyRegular(context, color: AppColors.textSecondary(context)),
              ),
              SizedBox(height: ScreenSize.height(context) * 0.06),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Ingresa tu correo';
                        if (!v.contains('@')) return 'Correo inválido';
                        return null;
                      },
                    ),
                    SizedBox(height: isSmall ? 12 : 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outlined),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Ingresa tu contraseña';
                        return null;
                      },
                    ),
                    SizedBox(height: isSmall ? 20 : 28),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: authState.status == AuthStatus.loading ? null : _handleLogin,
                        child: authState.status == AuthStatus.loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Iniciar sesión',
                                style: AppTextStyles.subtitleSemiBold(context),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              if (authState.error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          authState.error!,
                          style: AppTextStyles.caption(context, color: Colors.red[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (biometricEnabled && authState.status == AuthStatus.unauthenticated && authState.user != null) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final error = await ref.read(authProvider.notifier).tryBiometricLogin();
                      if (error != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(error),
                            backgroundColor: AppColors.urgenteLight,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.fingerprint),
                    label: Text(
                      'Iniciar con huella digital',
                      style: AppTextStyles.subtitleSemiBold(context),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
