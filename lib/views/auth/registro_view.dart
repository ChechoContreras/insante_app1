// lib/views/auth/registro_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/theme.dart';
import '../../utils/routes.dart';

class RegistroView extends StatefulWidget {
  const RegistroView({super.key});
  @override
  State<RegistroView> createState() => _RegistroViewState();
}

class _RegistroViewState extends State<RegistroView> {
  final _formKey    = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _apelCtrl   = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _telCtrl    = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _pass2Ctrl  = TextEditingController();
  String _rol       = 'acudiente';
  bool _obscure     = true;

  @override
  void dispose() {
    _nombreCtrl.dispose(); _apelCtrl.dispose(); _emailCtrl.dispose();
    _telCtrl.dispose();    _passCtrl.dispose(); _pass2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ctrl = context.read<AuthController>();
    final ok = await ctrl.register(
      nombre:   _nombreCtrl.text.trim(),
      apellido: _apelCtrl.text.trim(),
      email:    _emailCtrl.text.trim(),
      password: _passCtrl.text,
      rol:      _rol,
      telefono: _telCtrl.text.trim().isEmpty ? null : _telCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registro exitoso. Inicia sesión.'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
      context.go(AppRoutes.login);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ctrl.error ?? 'Error en el registro'),
          backgroundColor: AppTheme.alertRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthController>().loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear cuenta'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.login),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Rol selector
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Soy...', style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    )),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        _RolChip(rol: 'acudiente',     label: 'Acudiente',     icon: Icons.family_restroom, selected: _rol == 'acudiente',     onTap: () => setState(() => _rol = 'acudiente')),
                        _RolChip(rol: 'estudiante',    label: 'Estudiante',    icon: Icons.person,          selected: _rol == 'estudiante',    onTap: () => setState(() => _rol = 'estudiante')),
                        _RolChip(rol: 'docente',       label: 'Docente',       icon: Icons.cast_for_education, selected: _rol == 'docente',    onTap: () => setState(() => _rol = 'docente')),
                        _RolChip(rol: 'administrador', label: 'Administrador', icon: Icons.admin_panel_settings, selected: _rol == 'administrador', onTap: () => setState(() => _rol = 'administrador')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Nombre
              TextFormField(
                controller: _nombreCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),

              // Apellido
              TextFormField(
                controller: _apelCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Apellido',
                  prefixIcon: Icon(Icons.person_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),

              // Email
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) => (v == null || !v.contains('@')) ? 'Email inválido' : null,
              ),
              const SizedBox(height: 12),

              // Teléfono (opcional)
              TextFormField(
                controller: _telCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Teléfono (opcional)',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),

              // Contraseña
              TextFormField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null,
              ),
              const SizedBox(height: 12),

              // Confirmar contraseña
              TextFormField(
                controller: _pass2Ctrl,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  labelText: 'Confirmar contraseña',
                  prefixIcon: Icon(Icons.lock_outlined),
                ),
                validator: (v) => v != _passCtrl.text ? 'Las contraseñas no coinciden' : null,
              ),
              const SizedBox(height: 28),

              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: loading ? null : _submit,
                  icon: loading
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.how_to_reg),
                  label: Text(loading ? 'Registrando...' : 'Crear cuenta'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RolChip extends StatelessWidget {
  final String rol, label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _RolChip({required this.rol, required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Chip(
          avatar: Icon(icon, size: 16, color: selected ? Colors.white : AppTheme.primaryBlue),
          label: Text(label, style: TextStyle(color: selected ? Colors.white : AppTheme.primaryBlue, fontSize: 12)),
          backgroundColor: selected ? AppTheme.primaryBlue : Colors.transparent,
          side: BorderSide(color: AppTheme.primaryBlue),
        ),
      );
}
