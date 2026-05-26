// lib/controllers/mensaje_controller.dart
import 'package:flutter/material.dart';
import '../models/mensaje_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class MensajeController extends ChangeNotifier {
  final _api = ApiService();

  List<MensajeModel> _recibidos = [];
  List<MensajeModel> _enviados  = [];
  List<MensajeModel> _guardados = [];
  bool    _loading  = false;
  String? _error;
  int     _noLeidos = 0;

  List<MensajeModel> get recibidos => _recibidos;
  List<MensajeModel> get enviados  => _enviados;
  List<MensajeModel> get guardados => _guardados;
  bool    get loading  => _loading;
  String? get error    => _error;
  int     get noLeidos => _noLeidos;

  // ── Bandeja de entrada  →  GET /mensajes/inbox ────────
  Future<void> fetchRecibidos() async {
    _setLoading(true);
    try {
      final res  = await _api.get(AppConstants.mensajesInbox,
          queryParams: {'page': '1', 'limit': '50'});
      // El backend responde { success, data: { items: [...], total, ... } }
      // o a veces data es directamente la lista. Manejamos ambos.
      final raw  = res['data'];
      // FIX: backend usa paginated → data es lista directa, no data.items
      final list = (raw is List ? raw : (raw is Map ? (raw['items'] ?? []) : [])) as List<dynamic>;
      _recibidos = list
          .map((j) => MensajeModel.fromJson(j as Map<String, dynamic>))
          .toList();
      // Actualizar contador de no leídos localmente
      _noLeidos = _recibidos.where((m) => !m.leido).length;
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Error al cargar mensajes.';
    } finally {
      _setLoading(false);
    }
  }

  // ── Mensajes enviados  →  GET /mensajes/enviados ──────
  Future<void> fetchEnviados() async {
    _setLoading(true);
    try {
      final res  = await _api.get(AppConstants.mensajesEnviados,
          queryParams: {'page': '1', 'limit': '50'});
      final raw  = res['data'];
      final list = (raw is List ? raw : (raw is Map ? (raw['items'] ?? []) : [])) as List<dynamic>;
      _enviados = list
          .map((j) => MensajeModel.fromJson(j as Map<String, dynamic>, enviado: true))
          .toList();
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Error al cargar mensajes enviados.';
    } finally {
      _setLoading(false);
    }
  }

  // ── Mensajes guardados  →  GET /mensajes/guardados ────
  Future<void> fetchGuardados() async {
    _setLoading(true);
    try {
      final res  = await _api.get(AppConstants.mensajesGuardados);
      final raw  = res['data'];
      final list = (raw is Map ? raw['items'] : raw) as List<dynamic>? ?? [];
      _guardados = list
          .map((j) => MensajeModel.fromJson(j as Map<String, dynamic>))
          .toList();
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Error al cargar mensajes guardados.';
    } finally {
      _setLoading(false);
    }
  }

  // ── Contador no leídos  →  GET /mensajes/no-leidos ───
  Future<void> fetchContadorNoLeidos() async {
    try {
      final res = await _api.get(AppConstants.mensajesNoLeidos);
      // El backend devuelve { data: { no_leidos: N } }
      final data = res['data'];
      if (data is Map) {
        _noLeidos = (data['total'] ?? data['no_leidos'] ?? data['count'] ?? 0) as int;
      }
      notifyListeners();
    } catch (_) {
      // Silencioso: el badge simplemente no se actualiza
    }
  }

  // ── Enviar mensaje  →  POST /mensajes ─────────────────
  // Campos reales del backend: id_destinatario, asunto, contenido
  Future<bool> enviarMensaje({
    required int    idDestinatario,
    required String asunto,
    required String contenido,    // ← "contenido", NO "cuerpo"
    String? filePath,
  }) async {
    _setLoading(true);
    try {
      if (filePath != null) {
        await _api.postMultipart(
          AppConstants.mensajes,
          {
            'id_destinatario': idDestinatario.toString(),
            'asunto':          asunto,
            'contenido':       contenido,
          },
          filePath: filePath,
          fieldName: 'archivo_adjunto',   // nombre del campo en multer
        );
      } else {
        await _api.post(AppConstants.mensajes, {
          'id_destinatario': idDestinatario,
          'asunto':          asunto,
          'contenido':       contenido,
        });
      }
      await fetchEnviados();
      await fetchContadorNoLeidos();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Error al enviar mensaje.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Leer mensaje  →  GET /mensajes/:id ───────────────
  // Al llamar este endpoint el backend marca automáticamente como leído
  Future<MensajeModel?> leerMensaje(int idMensaje) async {
    try {
      final res  = await _api.get('${AppConstants.mensajes}/$idMensaje');
      final data = res['data'] as Map<String, dynamic>?;
      if (data == null) return null;
      final m = MensajeModel.fromJson(data);
      // Actualizar en lista local
      final idx = _recibidos.indexWhere((x) => x.idMensaje == idMensaje);
      if (idx != -1) {
        _recibidos[idx] = MensajeModel(
          idMensaje:           m.idMensaje,
          asunto:              m.asunto,
          contenido:           m.contenido,
          leido:               true,
          guardado:            m.guardado,
          createdAt:           m.createdAt,
          archivoAdjunto:      m.archivoAdjunto,
          remitenteNombre:     m.remitenteNombre,
          remitenteApellido:   m.remitenteApellido,
          remitenteFoto:       m.remitenteFoto,
          destinatarioNombre:  m.destinatarioNombre,
          destinatarioApellido: m.destinatarioApellido,
        );
        _noLeidos = _recibidos.where((x) => !x.leido).length;
        notifyListeners();
      }
      return m;
    } catch (_) {
      return null;
    }
  }

  // ── marcarLeido: alias de leerMensaje ───────────────
  Future<void> marcarLeido(int idMensaje) async {
    await leerMensaje(idMensaje);
  }

  // ── Guardar / desmarcar  →  PATCH /mensajes/:id/guardar
  Future<void> toggleGuardado(int idMensaje, bool guardar) async {
    try {
      await _api.patch(
        '${AppConstants.mensajes}/$idMensaje/guardar',
        {'guardado': guardar},
      );
      // Actualizar localmente en todas las listas
      _actualizarGuardadoLocal(_recibidos, idMensaje, guardar);
      _actualizarGuardadoLocal(_enviados, idMensaje, guardar);
      notifyListeners();
    } catch (_) {}
  }

  void _actualizarGuardadoLocal(
      List<MensajeModel> lista, int id, bool guardado) {
    final idx = lista.indexWhere((m) => m.idMensaje == id);
    if (idx != -1) {
      final m = lista[idx];
      lista[idx] = MensajeModel(
        idMensaje:            m.idMensaje,
        asunto:               m.asunto,
        contenido:            m.contenido,
        leido:                m.leido,
        guardado:             guardado,
        createdAt:            m.createdAt,
        archivoAdjunto:       m.archivoAdjunto,
        esMio:                m.esMio,
        remitenteNombre:      m.remitenteNombre,
        remitenteApellido:    m.remitenteApellido,
        remitenteFoto:        m.remitenteFoto,
        destinatarioNombre:   m.destinatarioNombre,
        destinatarioApellido: m.destinatarioApellido,
      );
    }
  }

  // ── Eliminar  →  DELETE /mensajes/:id ────────────────
  Future<void> eliminarMensaje(int idMensaje) async {
    try {
      await _api.delete('${AppConstants.mensajes}/$idMensaje');
      _recibidos.removeWhere((m) => m.idMensaje == idMensaje);
      _enviados.removeWhere((m)  => m.idMensaje == idMensaje);
      _guardados.removeWhere((m) => m.idMensaje == idMensaje);
      _noLeidos = _recibidos.where((m) => !m.leido).length;
      notifyListeners();
    } catch (_) {}
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}