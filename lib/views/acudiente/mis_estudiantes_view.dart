// lib/views/acudiente/mis_estudiantes_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class MisEstudiantesView extends StatefulWidget {
  const MisEstudiantesView({super.key});
  @override
  State<MisEstudiantesView> createState() => _MisEstudiantesViewState();
}

class _MisEstudiantesViewState extends State<MisEstudiantesView> {
  List<Map<String, dynamic>> _estudiantes = [];
  bool    _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() { _loading = true; _error = null; });
    try {
      // GET /usuarios/me devuelve { estudiantes: [...] } para el acudiente
      final res  = await ApiService().get(AppConstants.usuariosMe);
      final data = res['data'] as Map<String, dynamic>? ?? {};
      final list = (data['estudiantes'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      setState(() { _estudiantes = list; _loading = false; });
    } catch (e) {
      setState(() { _loading = false; _error = 'Error al cargar: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const InsanteAppBar(title: 'Mis estudiantes'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppTheme.textLight),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textMid)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(onPressed: _cargar,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar')),
                  ],
                ))
              : _estudiantes.isEmpty
                  ? const EmptyState(
                      icon: Icons.people_outline,
                      message: 'No tienes estudiantes vinculados.\nContacta al administrador.')
                  : RefreshIndicator(
                      onRefresh: _cargar,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _estudiantes.length,
                        itemBuilder: (ctx, i) =>
                            _EstudianteCard(estudiante: _estudiantes[i]),
                      ),
                    ),
    );
  }
}

class _EstudianteCard extends StatelessWidget {
  final Map<String, dynamic> estudiante;
  const _EstudianteCard({required this.estudiante});

  @override
  Widget build(BuildContext context) {
    final nombre       = '${estudiante['nombre'] ?? ''} ${estudiante['apellido'] ?? ''}'.trim();
    final foto         = estudiante['foto_perfil'] as String?;
    final cursoActual  = estudiante['curso_actual'] as String?;
    final parentesco   = estudiante['parentesco'] as String?;
    final inicial      = nombre.isNotEmpty ? nombre[0].toUpperCase() : 'E';

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          // Avatar
          CircleAvatar(
            radius: 32,
            backgroundColor: AppTheme.primaryBlue,
            backgroundImage: (foto != null && foto.isNotEmpty)
                ? NetworkImage(foto) : null,
            onBackgroundImageError: foto != null ? (_, __) {} : null,
            child: (foto == null || foto.isEmpty)
                ? Text(inicial, style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold,
                    color: Colors.white))
                : null,
          ),
          const SizedBox(width: 16),

          // Info
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nombre, style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16,
                  color: AppTheme.primaryBlueDark)),
              if (parentesco != null) ...[
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.family_restroom,
                      size: 14, color: AppTheme.textMid),
                  const SizedBox(width: 4),
                  Text(parentesco, style: const TextStyle(
                      fontSize: 12, color: AppTheme.textMid)),
                ]),
              ],
              if (cursoActual != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.school_outlined,
                        size: 13, color: AppTheme.primaryBlue),
                    const SizedBox(width: 4),
                    Text(cursoActual, style: const TextStyle(
                        fontSize: 12, color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w600)),
                  ]),
                ),
              ],
            ],
          )),

          // Indicador
          Container(
            width: 10, height: 10,
            decoration: const BoxDecoration(
              color: AppTheme.successGreen,
              shape: BoxShape.circle,
            ),
          ),
        ]),
      ),
    );
  }
}
