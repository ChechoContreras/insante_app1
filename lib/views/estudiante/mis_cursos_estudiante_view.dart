// lib/views/estudiante/mis_cursos_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class MisCursosEstudianteView extends StatefulWidget {
  const MisCursosEstudianteView({super.key});
  @override
  State<MisCursosEstudianteView> createState() =>
      _MisCursosEstudianteViewState();
}

class _MisCursosEstudianteViewState extends State<MisCursosEstudianteView> {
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
                    const Icon(Icons.error_outline, size: 48,
                        color: AppTheme.textLight),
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
                      message: 'No tienes cursos matriculados.\nContacta al administrador.')
                  : RefreshIndicator(
                      onRefresh: _cargar,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _cursos.length,
                        itemBuilder: (ctx, i) =>
                            _CursoCard(curso: _cursos[i]),
                      ),
                    ),
    );
  }
}

// ── Tarjeta de curso con docentes ─────────────────────────
class _CursoCard extends StatefulWidget {
  final Map<String, dynamic> curso;
  const _CursoCard({required this.curso});
  @override
  State<_CursoCard> createState() => _CursoCardState();
}

class _CursoCardState extends State<_CursoCard> {
  List<Map<String, dynamic>> _docentes = [];
  bool _expandido = false;
  bool _cargando  = false;
  bool _cargado   = false;

  Future<void> _cargarDocentes() async {
    if (_cargado) return;
    setState(() => _cargando = true);
    try {
      final id  = widget.curso['id_curso'] as int;
      final res = await ApiService().get(
          '${AppConstants.cursos}/$id/docentes');
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      setState(() {
        _docentes = list.cast<Map<String, dynamic>>();
        _cargando = false;
        _cargado  = true;
      });
    } catch (_) {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nombre  = widget.curso['nombre']  as String? ?? '';
    final nivel   = widget.curso['nivel']   as String? ?? '';
    final grado   = widget.curso['grado']?.toString() ?? '';
    final seccion = widget.curso['seccion'] as String? ?? '';

    final color = switch (nivel) {
      'primaria'   => AppTheme.successGreen,
      'secundaria' => AppTheme.primaryBlue,
      _            => AppTheme.alertOrange,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(children: [
        // ── Header ──────────────────────────────────
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            setState(() => _expandido = !_expandido);
            if (!_cargado) _cargarDocentes();
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              // Ícono nivel
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.school_outlined, color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16,
                      color: AppTheme.primaryBlueDark)),
                  const SizedBox(height: 4),
                  Row(children: [
                    // Badge nivel
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(nivel, style: TextStyle(
                          fontSize: 10, color: color,
                          fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 6),
                    Text('Grado $grado · Sección $seccion',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textMid)),
                  ]),
                ],
              )),
              // Flecha expandir
              Column(children: [
                Icon(
                  _expandido
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppTheme.textMid,
                ),
                if (_cargado && _docentes.isNotEmpty)
                  Text('${_docentes.length} doc.',
                      style: TextStyle(fontSize: 10, color: color,
                          fontWeight: FontWeight.w600)),
              ]),
            ]),
          ),
        ),

        // ── Docentes (expandible) ────────────────────
        if (_expandido) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(children: [
              const Icon(Icons.person_outline,
                  size: 14, color: AppTheme.textMid),
              const SizedBox(width: 6),
              const Text('Docentes',
                  style: TextStyle(fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMid)),
            ]),
          ),
          if (_cargando)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_docentes.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text('Sin docentes asignados',
                  style: TextStyle(color: AppTheme.textMid, fontSize: 13)),
            )
          else
            ...List.generate(_docentes.length, (i) {
              final d       = _docentes[i];
              final nombre  = '${d['nombre'] ?? ''} ${d['apellido'] ?? ''}'.trim();
              final materia = d['materia'] as String? ?? '';
              final foto    = d['foto_perfil'] as String?;
              final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : 'D';

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 2),
                leading: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryBlue.withOpacity(0.15),
                  backgroundImage: (foto != null && foto.isNotEmpty)
                      ? NetworkImage(foto) : null,
                  onBackgroundImageError:
                      foto != null ? (_, __) {} : null,
                  child: (foto == null || foto.isEmpty)
                      ? Text(inicial, style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w700))
                      : null,
                ),
                title: Text(nombre, style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
                subtitle: Row(children: [
                  const Icon(Icons.book_outlined,
                      size: 12, color: AppTheme.alertOrange),
                  const SizedBox(width: 4),
                  Text(materia, style: const TextStyle(
                      fontSize: 12, color: AppTheme.alertOrange,
                      fontWeight: FontWeight.w500)),
                ]),
              );
            }),
          const SizedBox(height: 4),
        ],
      ]),
    );
  }
}
