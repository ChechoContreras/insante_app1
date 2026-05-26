// lib/controllers/notif_controller.dart
import 'package:flutter/material.dart';
import '../models/notificacion_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class NotifController extends ChangeNotifier {
  final _api = ApiService();

  List<NotificacionModel> _notificaciones = [];
  bool    _loading = false;
  String? _error;
  int     _totalNoLeidas = 0;

  List<NotificacionModel> get notificaciones   => _notificaciones;
  bool                    get loading          => _loading;
  String?                 get error            => _error;
  // Usamos el contador del backend si está disponible, si no contamos localmente
  int get noLeidas => _totalNoLeidas > 0
      ? _totalNoLeidas
      : _notificaciones.where((n) => !n.leida).length;

  // ── GET /notificaciones ───────────────────────────────
  // FIX CRÍTICO: el backend usa res$.ok (no paginated) y devuelve:
  // { success, data: { rows: [...], total: N, unread: N } }
  // data NO es la lista directa — es un objeto con rows adentro
  Future<void> fetchNotificaciones() async {
    _setLoading(true);
    _error = null;
    try {
      final res  = await _api.get(
        AppConstants.notif,
        queryParams: {'page': '1', 'limit': '30'},
      );

      final data = res['data'];

      List<dynamic> list = [];
      if (data is Map) {
        // Formato real: { rows: [...], total: N, unread: N }
        list           = (data['rows'] ?? data['items'] ?? []) as List<dynamic>;
        _totalNoLeidas = (data['unread'] ?? 0) as int;
      } else if (data is List) {
        // Fallback: si alguna vez devuelve lista directa
        list           = data;
        _totalNoLeidas = 0;
      }

      _notificaciones = list
          .map((j) => NotificacionModel.fromJson(j as Map<String, dynamic>))
          .toList();
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Error al cargar notificaciones: $e';
    }
    _setLoading(false);
  }

  // ── PATCH /notificaciones/:id/leer ───────────────────
  Future<void> marcarLeida(int idNotif) async {
    try {
      await _api.patch('${AppConstants.notif}/$idNotif/leer', {});
      final idx = _notificaciones.indexWhere(
          (n) => n.idNotificacion == idNotif);
      if (idx != -1) {
        final n = _notificaciones[idx];
        _notificaciones[idx] = NotificacionModel(
          idNotificacion: n.idNotificacion,
          titulo:  n.titulo,
          cuerpo:  n.cuerpo,
          tipo:    n.tipo,
          leida:   true,
          createdAt: n.createdAt,
          idReferencia: n.idReferencia,
        );
        if (_totalNoLeidas > 0) _totalNoLeidas--;
        notifyListeners();
      }
    } catch (_) {}
  }

  // ── PATCH /notificaciones/leer-todas ─────────────────
  Future<void> marcarTodasLeidas() async {
    try {
      await _api.patch(AppConstants.notifLeerTodas, {});
      _notificaciones = _notificaciones.map((n) => NotificacionModel(
        idNotificacion: n.idNotificacion,
        titulo: n.titulo, cuerpo: n.cuerpo,
        tipo: n.tipo, leida: true, createdAt: n.createdAt,
        idReferencia: n.idReferencia,
      )).toList();
      _totalNoLeidas = 0;
      notifyListeners();
    } catch (_) {}
  }

  // ── POST /notificaciones/recordatorios ────────────────
  Future<bool> crearRecordatorio({
    required String titulo,
    required String mensaje,
    required String fechaHora,
    int? idTarea,
    int? idActividad,
  }) async {
    try {
      await _api.post(AppConstants.notifRecordatorios, {
        'titulo':     titulo,
        'mensaje':    mensaje,
        'fecha_hora': fechaHora,
        if (idTarea     != null) 'id_tarea':     idTarea,
        if (idActividad != null) 'id_actividad': idActividad,
      });
      return true;
    } catch (_) { return false; }
  }

  void _setLoading(bool v) { _loading = v; notifyListeners(); }
}