// lib/controllers/aviso_controller.dart
import 'package:flutter/material.dart';
import '../models/aviso_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class AvisoController extends ChangeNotifier {
  final _api = ApiService();

  List<AvisoModel> _avisos = [];
  bool _loading = false;
  String? _error;
  int _total = 0;
  int _page = 1;
  static const int _limit = 20;

  List<AvisoModel> get avisos   => _avisos;
  bool             get loading  => _loading;
  String?          get error    => _error;
  int              get total    => _total;
  bool             get hasMore  => _avisos.length < _total;

  // ── Listar ────────────────────────────────────────────
  Future<void> fetchAvisos({
    String? prioridad,
    int? idCategoria,
    String? search,
    bool reset = true,
  }) async {
    if (reset) {
      _page = 1;
      _avisos = [];
    }
    _setLoading(true);
    try {
      final params = <String, String>{
        'page':  _page.toString(),
        'limit': _limit.toString(),
        if (prioridad != null) 'prioridad': prioridad,
        if (idCategoria != null) 'id_categoria': idCategoria.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final res  = await _api.get(AppConstants.avisos, queryParams: params);
      // FIX: cast seguro — paginated devuelve data como lista directa
      final raw  = res['data'];
      final data = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      final nuevos = data.map((j) => AvisoModel.fromJson(j as Map<String, dynamic>)).toList();
      final pag  = res['pagination'] as Map<String, dynamic>?;
      _total = (pag?['total'] ?? res['total'] ?? nuevos.length) as int;
      if (reset) {
        _avisos = nuevos;
      } else {
        _avisos.addAll(nuevos);
      }
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Error al cargar avisos.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMore({String? prioridad, int? idCategoria}) async {
    if (!hasMore || _loading) return;
    _page++;
    await fetchAvisos(prioridad: prioridad, idCategoria: idCategoria, reset: false);
  }

  // ── Confirmar lectura ─────────────────────────────────
  Future<bool> confirmarLectura(int idAviso) async {
    try {
      await _api.post('${AppConstants.avisos}/$idAviso/confirmar', {});
      final idx = _avisos.indexWhere((a) => a.idAviso == idAviso);
      if (idx != -1) {
        // Refrescar ese aviso
        await fetchAvisos(reset: true);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Crear aviso (docente/admin) ───────────────────────
  Future<bool> crearAviso({
    required String titulo,
    required String contenido,
    required String prioridad,
    int? idCategoria,
    int? idCurso,
    bool esGlobal = false,
    String? fechaVencimiento,
    bool requiereConfirmacion = false,
    List<int> etiquetas = const [],
    String? archivoPath,           // ← ruta del archivo adjunto
  }) async {
    _setLoading(true);
    try {
      if (archivoPath != null) {
        // Con adjunto → multipart/form-data
        await _api.postMultipart(AppConstants.avisos, {
          'titulo':                titulo,
          'contenido':             contenido,
          'prioridad':             prioridad,
          if (idCategoria != null) 'id_categoria': idCategoria.toString(),
          if (idCurso     != null) 'id_curso':     idCurso.toString(),
          'es_global':             esGlobal.toString(),
          if (fechaVencimiento != null) 'fecha_vencimiento': fechaVencimiento,
          'requiere_confirmacion': requiereConfirmacion.toString(),
          'etiquetas':             etiquetas.join(','),
        }, filePath: archivoPath, fieldName: 'archivo_adjunto');
      } else {
        await _api.post(AppConstants.avisos, {
          'titulo':                 titulo,
          'contenido':              contenido,
          'prioridad':              prioridad,
          if (idCategoria != null) 'id_categoria': idCategoria,
          if (idCurso != null)     'id_curso': idCurso,
          'es_global':              esGlobal,
          if (fechaVencimiento != null) 'fecha_vencimiento': fechaVencimiento,
          'requiere_confirmacion':  requiereConfirmacion,
          'etiquetas':              etiquetas,
        });
      }
      await fetchAvisos(reset: true);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Error al crear aviso.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Lecturas de un aviso (docente) ────────────────────
  Future<List<Map<String, dynamic>>> fetchLecturas(int idAviso) async {
    try {
      final res = await _api.get('${AppConstants.avisos}/$idAviso/lecturas');
      return (res['data'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}