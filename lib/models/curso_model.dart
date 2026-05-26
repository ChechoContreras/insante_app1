// lib/models/curso_model.dart

class CursoModel {
  final int idCurso;
  final String nombre;
  final String? grado;
  final String? grupo;
  final String? jornada;
  final int anioLectivo;

  const CursoModel({
    required this.idCurso,
    required this.nombre,
    this.grado,
    this.grupo,
    this.jornada,
    required this.anioLectivo,
  });

  factory CursoModel.fromJson(Map<String, dynamic> json) => CursoModel(
        idCurso:     json['id_curso'] as int,
        nombre:      json['nombre'] as String,
        grado:       json['grado'] as String?,
        grupo:       json['grupo'] as String?,
        jornada:     json['jornada'] as String?,
        anioLectivo: json['anio_lectivo'] as int? ?? DateTime.now().year,
      );
}
