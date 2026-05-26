// lib/controllers/agenda_controller.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../models/aviso_model.dart';
import '../models/tarea_model.dart';
import '../models/actividad_model.dart';

class AgendaItem {
  final String   tipo;      // 'aviso' | 'tarea' | 'actividad'
  final String   titulo;
  final String?  subtitulo;
  final String   prioridad;
  final DateTime? fecha;
  final dynamic  data;

  const AgendaItem({
    required this.tipo,
    required this.titulo,
    this.subtitulo,
    required this.prioridad,
    this.fecha,
    this.data,
  });
}

class AgendaController extends ChangeNotifier {
  final _api = ApiService();

  List<AgendaItem> _items      = [];
  List<Map<String, dynamic>> _pendientes = [];
  bool    _loading = false;
  String? _error;

  List<AgendaItem> get items      => _items;
  List<Map<String, dynamic>> get pendientes => _pendientes;
  bool             get loading    => _loading;
  String?          get error      => _error;
  List<AgendaItem> get urgentes   =>
      _items.where((i) => i.prioridad == 'alta').toList();

  // ── GET /agenda ────────────────────────────────────────
  // FIX: el backend devuelve:
  // { success, data: [ lista plana con campos: tipo, titulo, prioridad,
  //   fecha_limite, curso, materia, contenido ] }
  // NO es un Map { avisos:[], tareas:[], actividades:[] }
  Future<void> fetchAgenda() async {
    _setLoading(true);
    _error = null;
    try {
      final res  = await _api.get(AppConstants.agenda);
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;

      _items = list.map((j) {
        final m         = j as Map<String, dynamic>;
        final tipo      = m['tipo'] as String? ?? 'aviso';
        final titulo    = m['titulo'] as String? ?? '';
        final prioridad = m['prioridad'] as String? ?? 'baja';
        // campo real del backend: fecha_limite
        final rawFecha  = m['fecha_limite'] ?? m['fecha'];
        final fecha     = rawFecha != null
            ? DateTime.tryParse(rawFecha.toString())
            : null;
        final curso     = m['curso'] as String?;
        final materia   = m['materia'] as String?;

        String? subtitulo;
        if (tipo == 'tarea')      subtitulo = materia ?? curso;
        else if (tipo == 'aviso') subtitulo = curso ?? 'Institucional';
        else                      subtitulo = curso;

        return AgendaItem(
          tipo:      tipo,
          titulo:    titulo,
          subtitulo: subtitulo,
          prioridad: prioridad,
          fecha:     fecha,
          data:      m,   // guardamos el map original
        );
      }).toList();

      // Ordenar: alta → media → baja, luego por fecha
      final prio = {'alta': 0, 'media': 1, 'baja': 2};
      _items.sort((a, b) {
        final cp = (prio[a.prioridad] ?? 2).compareTo(prio[b.prioridad] ?? 2);
        if (cp != 0) return cp;
        if (a.fecha == null && b.fecha == null) return 0;
        if (a.fecha == null) return 1;
        if (b.fecha == null) return -1;
        return a.fecha!.compareTo(b.fecha!);
      });

      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Error al cargar agenda: $e';
    }
    _setLoading(false);
  }

  // ── GET /agenda/pendientes ─────────────────────────────
  // Devuelve: { id_pendiente, tipo, titulo, fecha_limite, dias_restantes }
  Future<void> fetchPendientes() async {
    try {
      final res  = await _api.get(AppConstants.agendaPendientes);
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      _pendientes = list.cast<Map<String, dynamic>>();
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar pendientes: $e';
      notifyListeners();
    }
  }

  // ── PATCH /agenda/pendientes/:id/completar ─────────────
  Future<void> completarPendiente(int id) async {
    try {
      await _api.patch(
          '${AppConstants.agendaPendientes}/$id/completar', {});
      _pendientes.removeWhere((p) => p['id_pendiente'] == id);
      notifyListeners();
    } catch (_) {}
  }

  void _setLoading(bool v) { _loading = v; notifyListeners(); }
}