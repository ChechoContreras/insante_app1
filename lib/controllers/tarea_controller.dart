// lib/controllers/tarea_controller.dart
import 'package:flutter/material.dart';
import '../models/tarea_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class TareaController extends ChangeNotifier {
  final _api = ApiService();

  List<TareaModel> _tareas = [];
  bool _loading = false;
  String? _error;

  List<TareaModel> get tareas  => _tareas;
  bool             get loading => _loading;
  String?          get error   => _error;

  List<TareaModel> get pendientes =>
      _tareas.where((t) => !t.vencida).toList()
        ..sort((a, b) {
          // Ordenar por prioridad y fecha
          final prio = {'alta': 0, 'media': 1, 'baja': 2};
          final cmpPrio = (prio[a.prioridad] ?? 2)
              .compareTo(prio[b.prioridad] ?? 2);
          if (cmpPrio != 0) return cmpPrio;
          if (a.fechaEntrega == null) return 1;
          if (b.fechaEntrega == null) return -1;
          return a.fechaEntrega!.compareTo(b.fechaEntrega!);
        });

  Future<void> fetchTareas({String? prioridad, String? materia}) async {
    _setLoading(true);
    try {
      final params = <String, String>{
        'page': '1', 'limit': '50',
        if (prioridad != null) 'prioridad': prioridad,
        if (materia != null)   'materia':   materia,
      };
      final res  = await _api.get(AppConstants.tareas, queryParams: params);
      final raw  = res['data'];
      final data = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      _tareas = data.map((j) => TareaModel.fromJson(j as Map<String, dynamic>)).toList();
      _error  = null;
    } catch (e) {
      _error = 'Error al cargar tareas.';
    }
    // UN solo setLoading al final, sin finally doble
    _setLoading(false);
  }

  // Versión interna sin manejo de loading (para llamar desde crearTarea)
  Future<void> _fetchSilente() async {
    try {
      final res  = await _api.get(AppConstants.tareas,
          queryParams: {'page': '1', 'limit': '50'});
      final raw  = res['data'];
      final data = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      _tareas = data.map((j) => TareaModel.fromJson(j as Map<String, dynamic>)).toList();
    } catch (_) {}
    notifyListeners();
  }

  Future<bool> crearTarea({
    required String titulo,
    String? descripcion,
    required String materia,
    required String prioridad,
    required int idCurso,
    String? fechaEntrega,
    List<int> etiquetas = const [],
    String? archivoPath,
  }) async {
    _setLoading(true);
    try {
      if (archivoPath != null) {
        await _api.postMultipart(AppConstants.tareas, {
          'titulo':    titulo,
          if (descripcion != null) 'descripcion': descripcion,
          'materia':   materia,
          'prioridad': prioridad,
          'id_curso':  idCurso.toString(),
          if (fechaEntrega != null) 'fecha_entrega': fechaEntrega,
          'etiquetas': etiquetas.join(','),
        }, filePath: archivoPath, fieldName: 'archivo_adjunto');
      } else {
        await _api.post(AppConstants.tareas, {
          'titulo':    titulo,
          if (descripcion != null) 'descripcion': descripcion,
          'materia':   materia,
          'prioridad': prioridad,
          'id_curso':  idCurso,
          if (fechaEntrega != null) 'fecha_entrega': fechaEntrega,
          'etiquetas': etiquetas,
        });
      }
      await _fetchSilente(); // no vuelve a poner loading=true
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Error al crear tarea.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}