// lib/views/docente/mis_cursos_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class MisCursosView extends StatefulWidget {
  const MisCursosView({super.key});
  @override
  State<MisCursosView> createState() => _MisCursosViewState();
}

class _MisCursosViewState extends State<MisCursosView> {
  List<Map<String, dynamic>> _cursos = [];
  bool    _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _cargar(); }

  Future<void> _cargar() async {
    setState(() { _loading = true; _error = null; });
    try {
      final me     = await ApiService().get(AppConstants.usuariosMe);
      final meData = me['data'] as Map<String, dynamic>? ?? {};
      final ids    = (meData['id_cursos'] as List<dynamic>? ?? [])
          .map((e) => e as int).toList();

      final cursos = <Map<String, dynamic>>[];
      for (final id in ids) {
        try {
          final r = await ApiService().get('${AppConstants.cursos}/$id');
          final d = r['data'];
          if (d is Map<String, dynamic>) cursos.add(d);
        } catch (_) {}
      }
      setState(() { _cursos = cursos; _loading = false; });
    } catch (e) {
      setState(() { _loading = false; _error = 'Error: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const InsanteAppBar(title: 'Mis cursos'),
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
              : _cursos.isEmpty
                  ? const EmptyState(
                      icon: Icons.school_outlined,
                      message: 'No tienes cursos asignados.\nContacta al administrador.')
                  : RefreshIndicator(
                      onRefresh: _cargar,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _cursos.length,
                        itemBuilder: (ctx, i) => _CursoCard(curso: _cursos[i]),
                      ),
                    ),
    );
  }
}

// ── Tarjeta de curso expandible ───────────────────────────
class _CursoCard extends StatefulWidget {
  final Map<String, dynamic> curso;
  const _CursoCard({required this.curso});
  @override
  State<_CursoCard> createState() => _CursoCardState();
}

class _CursoCardState extends State<_CursoCard> {
  List<Map<String, dynamic>> _estudiantes = [];
  bool _expandido   = false;
  bool _cargando    = false;
  bool _cargado     = false;

  Future<void> _cargarEstudiantes() async {
    if (_cargado) return;
    setState(() => _cargando = true);
    try {
      final id  = widget.curso['id_curso'] as int;
      final res = await ApiService().get(
          '${AppConstants.cursos}/$id/estudiantes');
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      setState(() {
        _estudiantes = list.cast<Map<String, dynamic>>();
        _cargando    = false;
        _cargado     = true;
      });
    } catch (_) {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nombre  = widget.curso['nombre'] as String? ?? '';
    final nivel   = widget.curso['nivel']  as String? ?? '';
    final grado   = widget.curso['grado']?.toString() ?? '';

    final color = switch (nivel) {
      'primaria'   => AppTheme.successGreen,
      'secundaria' => AppTheme.primaryBlue,
      _            => AppTheme.alertOrange,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(children: [
        // Header del curso
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            setState(() => _expandido = !_expandido);
            if (!_cargado) _cargarEstudiantes();
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.school_outlined, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15,
                      color: AppTheme.primaryBlueDark)),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(nivel, style: TextStyle(
                          fontSize: 10, color: color,
                          fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 6),
                    Text('Grado $grado',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textMid)),
                  ]),
                ],
              )),
              // Indicador expandir y contador
              Column(children: [
                Icon(
                  _expandido
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppTheme.textMid,
                ),
                if (_cargado)
                  Text('${_estudiantes.length}',
                      style: TextStyle(
                          fontSize: 11, color: color,
                          fontWeight: FontWeight.w700)),
              ]),
            ]),
          ),
        ),

        // Lista de estudiantes (expandible)
        if (_expandido) ...[
          const Divider(height: 1),
          if (_cargando)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_estudiantes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Sin estudiantes matriculados',
                  style: TextStyle(color: AppTheme.textMid, fontSize: 13)),
            )
          else
            ...List.generate(_estudiantes.length, (i) {
              final est     = _estudiantes[i];
              final nombre  = '${est['nombre'] ?? ''} ${est['apellido'] ?? ''}'.trim();
              final email   = est['email'] as String? ?? '';
              final periodo = est['periodo'] as String? ?? '';
              final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : 'E';

              return ListTile(
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.primaryBlue.withOpacity(0.15),
                  child: Text(inicial, style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w700, fontSize: 13)),
                ),
                title: Text(nombre, style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
                subtitle: Text(email,
                    style: const TextStyle(fontSize: 11)),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(periodo, style: const TextStyle(
                      fontSize: 10, color: AppTheme.successGreen,
                      fontWeight: FontWeight.w600)),
                ),
              );
            }),
          const SizedBox(height: 4),
        ],
      ]),
    );
  }
}