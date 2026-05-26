// lib/models/actividad_model.dart

class ActividadModel {
  final int      idActividad;
  final String   titulo;
  final String?  descripcion;
  final String   tipo;
  final DateTime fecha;
  final String?  horaInicio;
  final String?  horaFin;
  final String?  lugar;
  final bool     esGlobal;
  final String?  curso;           // campo real: 'curso'
  final String?  creadorNombre;   // campo real: 'creador_nombre'
  final int?     idCurso;
  final int?     idCreador;

  const ActividadModel({
    required this.idActividad,
    required this.titulo,
    this.descripcion,
    required this.tipo,
    required this.fecha,
    this.horaInicio,
    this.horaFin,
    this.lugar,
    required this.esGlobal,
    this.curso,
    this.creadorNombre,
    this.idCurso,
    this.idCreador,
  });

  String get tipoLabel => switch (tipo) {
    'evaluacion'     => 'Evaluación',
    'examen'         => 'Examen',
    'evento'         => 'Evento',
    'excursion'      => 'Excursión',
    'izacion'        => 'Ización',
    'reunion_padres' => 'Reunión de padres',
    'otro'           => 'Otro',
    _                => tipo,
  };

  factory ActividadModel.fromJson(Map<String, dynamic> json) => ActividadModel(
    idActividad:   (json['id_actividad'] ?? 0) as int,
    titulo:        json['titulo']        as String? ?? '',
    descripcion:   json['descripcion']   as String?,
    tipo:          json['tipo']          as String? ?? 'otro',
    fecha:         DateTime.tryParse(json['fecha']?.toString() ?? '') ?? DateTime.now(),
    horaInicio:    json['hora_inicio']   as String?,
    horaFin:       json['hora_fin']      as String?,
    lugar:         json['lugar']         as String?,
    esGlobal:      (json['es_global'] ?? 0) == 1 || json['es_global'] == true,
    // FIX: campo real del backend es 'curso' no 'nombre_curso'
    curso:         json['curso']         as String?
                   ?? json['nombre_curso'] as String?,
    creadorNombre: json['creador_nombre'] as String?,
    idCurso:       json['id_curso']      as int?,
    idCreador:     json['id_creador']    as int?,
  );
}