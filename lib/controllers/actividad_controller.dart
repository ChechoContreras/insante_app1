// lib/controllers/actividad_controller.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../models/actividad_model.dart';

class ActividadController extends ChangeNotifier {
  final _api = ApiService();

  List<ActividadModel> _actividades = [];
  bool    _loading = false;
  String? _error;
  int     _total  = 0;

  List<ActividadModel> get actividades => _actividades;
  bool    get loading     => _loading;
  String? get error       => _error;
  int     get total       => _total;

  // ── GET /actividades ──────────────────────────────────
  Future<void> fetchActividades({
    String? tipo,
    String? fechaDesde,
    String? fechaHasta,
    int page = 1, int limit = 30,
    bool reset = false,
  }) async {
    if (reset) _actividades = [];
    _setLoading(true);
    _error = null;
    try {
      final params = <String, String>{
        'page': '$page', 'limit': '$limit',
        if (tipo       != null) 'tipo':       tipo,
        if (fechaDesde != null) 'fechaDesde': fechaDesde,
        if (fechaHasta != null) 'fechaHasta': fechaHasta,
      };
      final res  = await _api.get(AppConstants.actividades, queryParams: params);
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      final pag  = res['pagination'] as Map<String, dynamic>?;
      _total = (pag?['total'] ?? list.length) as int;
      _actividades = list
          .map((j) => ActividadModel.fromJson(j as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Error al cargar actividades';
    }
    _setLoading(false);
  }

  // ── GET /actividades/:id ──────────────────────────────
  Future<ActividadModel?> getOne(int id) async {
    try {
      final res = await _api.get('${AppConstants.actividades}/$id');
      final d   = res['data'] as Map<String, dynamic>?;
      return d != null ? ActividadModel.fromJson(d) : null;
    } catch (_) { return null; }
  }

  // ── POST /actividades ─────────────────────────────────
  Future<bool> crear({
    required String titulo,
    String?  descripcion,
    required String tipo,
    required String fecha,
    String?  horaInicio,
    String?  horaFin,
    String?  lugar,
    int?     idCurso,
    bool     esGlobal = false,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _api.post(AppConstants.actividades, {
        'titulo':      titulo,
        if (descripcion != null) 'descripcion': descripcion,
        'tipo':        tipo,
        'fecha':       fecha,
        if (horaInicio != null) 'hora_inicio': horaInicio,
        if (horaFin    != null) 'hora_fin':    horaFin,
        if (lugar      != null) 'lugar':       lugar,
        if (idCurso    != null) 'id_curso':    idCurso,
        'es_global':   esGlobal,
      });
      await fetchActividades(reset: true);
      return true;
    } on ApiException catch (e) {
      _error = e.message; notifyListeners(); return false;
    } catch (_) {
      _error = 'Error al crear actividad'; notifyListeners(); return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── PUT /actividades/:id ──────────────────────────────
  Future<bool> actualizar(int id, {
    required String titulo,
    String?  descripcion,
    required String tipo,
    required String fecha,
    String?  horaInicio,
    String?  horaFin,
    String?  lugar,
    bool     esGlobal = false,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _api.put('${AppConstants.actividades}/$id', {
        'titulo':      titulo,
        'descripcion': descripcion,
        'tipo':        tipo,
        'fecha':       fecha,
        'hora_inicio': horaInicio,
        'hora_fin':    horaFin,
        'lugar':       lugar,
        'es_global':   esGlobal,
      });
      await fetchActividades(reset: true);
      return true;
    } on ApiException catch (e) {
      _error = e.message; notifyListeners(); return false;
    } catch (_) {
      _error = 'Error al actualizar actividad'; notifyListeners(); return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── DELETE /actividades/:id ───────────────────────────
  Future<bool> eliminar(int id) async {
    try {
      await _api.delete('${AppConstants.actividades}/$id');
      _actividades.removeWhere((a) => a.idActividad == id);
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }

  void _setLoading(bool v) { _loading = v; notifyListeners(); }
}
