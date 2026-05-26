// lib/models/aviso_model.dart

class AvisoModel {
  final int      idAviso;
  final String   titulo;
  final String   contenido;
  final String   prioridad;
  final bool     esGlobal;
  final String?  archivoAdjunto;
  final DateTime? fechaPublicacion;
  final DateTime? fechaVencimiento;
  final bool     requiereConfirmacion;

  // FIX: backend devuelve autor_nombre + autor_apellido (no nombre_autor)
  final String  autorNombre;
  final String  autorApellido;

  // FIX: backend devuelve curso (no nombre_curso)
  final String? curso;

  final String? categoria;
  final String? categoriaColor;
  final List<String> etiquetas;

  // FIX: leido y confirmado vienen como campos directos int 0/1
  // (cuando hay JOIN con lecturas_avisos). Si no hay JOIN → null → false
  final bool leido;
  final bool confirmado;

  const AvisoModel({
    required this.idAviso,
    required this.titulo,
    required this.contenido,
    required this.prioridad,
    required this.esGlobal,
    this.archivoAdjunto,
    this.fechaPublicacion,
    this.fechaVencimiento,
    required this.requiereConfirmacion,
    required this.autorNombre,
    required this.autorApellido,
    this.curso,
    this.categoria,
    this.categoriaColor,
    this.etiquetas = const [],
    this.leido     = false,
    this.confirmado = false,
  });

  // Helpers para la UI
  String get nombreAutor => '$autorNombre $autorApellido'.trim();
  // Compatibilidad con widgets que usan nombreCurso
  String? get nombreCurso => curso;

  factory AvisoModel.fromJson(Map<String, dynamic> json) => AvisoModel(
        idAviso:  (json['id_aviso'] ?? 0) as int,
        titulo:   json['titulo']   as String? ?? '',
        contenido: json['contenido'] as String? ?? '',
        prioridad: json['prioridad'] as String? ?? 'baja',
        esGlobal:  (json['es_global'] ?? 0) == 1 || json['es_global'] == true,

        archivoAdjunto: json['archivo_adjunto'] as String?,
        fechaPublicacion: json['fecha_publicacion'] != null
            ? DateTime.tryParse(json['fecha_publicacion'].toString())
            : null,
        fechaVencimiento: json['fecha_vencimiento'] != null
            ? DateTime.tryParse(json['fecha_vencimiento'].toString())
            : null,
        requiereConfirmacion:
            (json['requiere_confirmacion'] ?? 0) == 1 ||
            json['requiere_confirmacion'] == true,

        // FIX: campos reales del backend
        autorNombre:   json['autor_nombre']   as String?
                       ?? json['nombre_autor'] as String? ?? '',
        autorApellido: json['autor_apellido'] as String?
                       ?? json['apellido_autor'] as String? ?? '',
        curso:         json['curso']          as String?
                       ?? json['nombre_curso'] as String?,

        categoria:      json['categoria']       as String?,
        categoriaColor: json['categoria_color'] as String?,

        // Etiquetas: lista de strings o lista de maps {nombre: ...}
        etiquetas: (() {
          final e = json['etiquetas'];
          if (e == null) return <String>[];
          if (e is List) {
            return e.map((x) {
              if (x is String) return x;
              if (x is Map)   return x['nombre'] as String? ?? '';
              return '';
            }).where((s) => s.isNotEmpty).toList();
          }
          return <String>[];
        })(),

        // leido / confirmado: 0/1 o bool
        leido:      (json['leido']      ?? 0) == 1 || json['leido']      == true,
        confirmado: (json['confirmado'] ?? 0) == 1 || json['confirmado'] == true,
      );
}