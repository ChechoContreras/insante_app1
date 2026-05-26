// lib/models/tarea_model.dart
class TareaModel {
  final int      idTarea;
  final String   titulo;
  final String?  descripcion;
  final String   materia;
  final String   prioridad;
  final DateTime? fechaEntrega;
  final String   nombreCurso;
  final String   nombreDocente;
  final DateTime createdAt;
  final String?  archivoAdjunto;
  final double?  puntajeMax;   // ← agregado: campo real del backend

  const TareaModel({
    required this.idTarea,
    required this.titulo,
    this.descripcion,
    required this.materia,
    required this.prioridad,
    this.fechaEntrega,
    required this.nombreCurso,
    required this.nombreDocente,
    required this.createdAt,
    this.archivoAdjunto,
    this.puntajeMax,
  });

  bool get vencida =>
      fechaEntrega != null && fechaEntrega!.isBefore(DateTime.now());

  int? get diasRestantes {
    if (fechaEntrega == null) return null;
    return fechaEntrega!.difference(DateTime.now()).inDays;
  }

  factory TareaModel.fromJson(Map<String, dynamic> json) => TareaModel(
        idTarea:        json['id_tarea'] as int,
        titulo:         json['titulo'] as String,
        descripcion:    json['descripcion'] as String?,
        materia:        json['materia'] as String? ?? '',
        prioridad:      json['prioridad'] as String? ?? 'baja',
        fechaEntrega:   json['fecha_entrega'] != null
            ? DateTime.tryParse(json['fecha_entrega'].toString())
            : null,
        nombreCurso:    json['nombre_curso']   as String? ?? '',
        nombreDocente:  json['nombre_docente'] as String? ?? '',
        createdAt:      DateTime.tryParse(json['created_at'] as String? ?? '') ??
                        DateTime.now(),
        archivoAdjunto: json['archivo_adjunto'] as String?,
        puntajeMax:     json['puntaje_max'] != null
            ? double.tryParse(json['puntaje_max'].toString())
            : null,
      );
}