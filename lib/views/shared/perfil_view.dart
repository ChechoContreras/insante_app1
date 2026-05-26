// lib/views/shared/perfil_view.dart
import 'dart:io';                                    // ← necesario para File
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';     // ← necesario para ImagePicker
import '../../controllers/auth_controller.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import 'widgets.dart';

class PerfilView extends StatefulWidget {
  const PerfilView({super.key});
  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  final _nombreCtrl   = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _telCtrl      = TextEditingController();
  final _passActCtrl  = TextEditingController();
  final _passNvCtrl   = TextEditingController();

  bool  _saving      = false;
  bool  _obscureAct  = true;
  bool  _obscureNv   = true;
  File? _fotoSeleccionada;           // ← File viene de dart:io

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthController>().currentUser;
    if (user != null) {
      _nombreCtrl.text   = user.nombre;
      _apellidoCtrl.text = user.apellido;
      _telCtrl.text      = user.telefono ?? '';
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose(); _apellidoCtrl.dispose(); _telCtrl.dispose();
    _passActCtrl.dispose(); _passNvCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFoto() async {
    final opcion = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: AppTheme.dividerGray,
                  borderRadius: BorderRadius.circular(2))),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: AppTheme.primaryBlue),
            title: const Text('Tomar foto'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library, color: AppTheme.primaryBlue),
            title: const Text('Elegir de galería'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (opcion == null) return;
    final img = await ImagePicker().pickImage(
        source: opcion, maxWidth: 800, maxHeight: 800, imageQuality: 80);
    if (img != null && mounted) {
      setState(() => _fotoSeleccionada = File(img.path));
    }
  }

  Future<void> _guardarPerfil() async {
    setState(() => _saving = true);
    try {
      if (_fotoSeleccionada != null) {
        await ApiService().putMultipart(
          AppConstants.usuariosMe,
          filePath: _fotoSeleccionada!.path,
        );
        setState(() => _fotoSeleccionada = null);
      }
      await ApiService().put(AppConstants.usuariosMe, {
        'nombre':   _nombreCtrl.text.trim(),
        'apellido': _apellidoCtrl.text.trim(),
        'telefono': _telCtrl.text.trim(),
      });
      await context.read<AuthController>().refreshUser();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Perfil actualizado'),
          backgroundColor: AppTheme.successGreen,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppTheme.alertRed,
        ));
      }
    }
    setState(() => _saving = false);
  }

  Future<void> _cambiarPass() async {
    if (_passNvCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Mínimo 6 caracteres'),
        backgroundColor: AppTheme.alertRed,
      ));
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiService().put(AppConstants.usuariosMePass, {
        'password_actual': _passActCtrl.text,
        'password_nueva':  _passNvCtrl.text,
      });
      _passActCtrl.clear();
      _passNvCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Contraseña actualizada'),
          backgroundColor: AppTheme.successGreen,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppTheme.alertRed,
        ));
      }
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;

    return Scaffold(
      appBar: const InsanteAppBar(title: 'Mi Perfil'),
      body: LoadingOverlay(
        loading: _saving,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    _AvatarFoto(
                      fotoUrl:   user?.fotoPerfil,
                      nombre:    user?.nombre ?? '',
                      radius:    42,
                      fontSize:  32,
                      localFile: _fotoSeleccionada,
                    ),
                    GestureDetector(
                      onTap: _seleccionarFoto,
                      child: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.accentYellow,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt,
                            size: 16, color: AppTheme.primaryBlueDark),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(user?.nombreCompleto ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_rolLabel(user?.rol),
                      style: const TextStyle(color: Colors.white,
                          fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                Text(user?.email ?? '',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textMid)),
              ]),
            ),

            const SizedBox(height: 24),
            const _SectionTitle(title: 'Datos personales', icon: Icons.person_outlined),
            const SizedBox(height: 10),
            TextFormField(controller: _nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre',
                    prefixIcon: Icon(Icons.person_outlined))),
            const SizedBox(height: 10),
            TextFormField(controller: _apellidoCtrl,
                decoration: const InputDecoration(labelText: 'Apellido',
                    prefixIcon: Icon(Icons.person_outlined))),
            const SizedBox(height: 10),
            TextFormField(controller: _telCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Teléfono',
                    prefixIcon: Icon(Icons.phone_outlined))),
            const SizedBox(height: 14),
            SizedBox(height: 44,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _guardarPerfil,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Guardar cambios'),
              ),
            ),

            const SizedBox(height: 28),
            const _SectionTitle(title: 'Cambiar contraseña', icon: Icons.lock_outlined),
            const SizedBox(height: 10),
            TextFormField(
              controller: _passActCtrl, obscureText: _obscureAct,
              decoration: InputDecoration(
                labelText: 'Contraseña actual',
                prefixIcon: const Icon(Icons.lock_outlined),
                suffixIcon: IconButton(
                  icon: Icon(_obscureAct ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscureAct = !_obscureAct),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _passNvCtrl, obscureText: _obscureNv,
              decoration: InputDecoration(
                labelText: 'Nueva contraseña',
                prefixIcon: const Icon(Icons.lock_outlined),
                suffixIcon: IconButton(
                  icon: Icon(_obscureNv ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscureNv = !_obscureNv),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(height: 44,
              child: OutlinedButton.icon(
                onPressed: _saving ? null : _cambiarPass,
                icon: const Icon(Icons.key, size: 18),
                label: const Text('Cambiar contraseña'),
              ),
            ),

            const SizedBox(height: 28),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.alertRed),
              title: const Text('Cerrar sesión',
                  style: TextStyle(color: AppTheme.alertRed)),
              onTap: () async {
                await context.read<AuthController>().logout();
                if (context.mounted) context.go(AppRouteNames.login);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _rolLabel(String? rol) {
    switch (rol) {
      case 'acudiente':     return 'Acudiente';
      case 'docente':       return 'Docente';
      case 'estudiante':    return 'Estudiante';
      case 'administrador': return 'Administrador';
      default:              return 'Usuario';
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});
  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: AppTheme.primaryBlue, size: 18),
    const SizedBox(width: 8),
    Text(title, style: const TextStyle(
        fontWeight: FontWeight.w700, fontSize: 15, color: AppTheme.primaryBlue)),
  ]);
}

// ── Avatar: foto local > URL de red > inicial ─────────────
class _AvatarFoto extends StatelessWidget {
  final String? fotoUrl;
  final String  nombre;
  final double  radius;
  final double  fontSize;
  final File?   localFile;          // ← File de dart:io

  const _AvatarFoto({
    required this.fotoUrl,
    required this.nombre,
    this.radius    = 28,
    this.fontSize  = 20,
    this.localFile,
  });

  @override
  Widget build(BuildContext context) {
    final inicial    = nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U';
    final tieneLocal = localFile != null;
    final tieneUrl   = fotoUrl != null && fotoUrl!.trim().isNotEmpty;

    ImageProvider? img;
    if (tieneLocal)    img = FileImage(localFile!);
    else if (tieneUrl) img = NetworkImage(fotoUrl!);

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.primaryBlue,
      backgroundImage: img,
      onBackgroundImageError: img != null ? (_, __) {} : null,
      child: img != null
          ? null
          : Text(inicial, style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white)),
    );
  }
}