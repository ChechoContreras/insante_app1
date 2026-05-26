// lib/models/mensaje_model.dart

class MensajeModel {
  final int      idMensaje;
  final String   asunto;
  final String   contenido;
  final bool     leido;
  final bool     guardado;
  final DateTime createdAt;
  final String?  archivoAdjunto;
  final bool     esMio;

  // Campos reales del backend (inbox): remitente_nombre, remitente_apellido
  final String? remitenteNombre;
  final String? remitenteApellido;
  final String? remitenteFoto;

  // Campos reales del backend (sent): destinatario_nombre, destinatario_apellido
  final String? destinatarioNombre;
  final String? destinatarioApellido;

  const MensajeModel({
    required this.idMensaje,
    required this.asunto,
    required this.contenido,
    required this.leido,
    this.guardado = false,
    required this.createdAt,
    this.archivoAdjunto,
    this.esMio = false,
    this.remitenteNombre,
    this.remitenteApellido,
    this.remitenteFoto,
    this.destinatarioNombre,
    this.destinatarioApellido,
  });

  // Helpers para UI
  String get nombreRemitente =>
      [remitenteNombre, remitenteApellido].where((s) => s != null && s.isNotEmpty).join(' ');

  String get nombreDestinatario =>
      [destinatarioNombre, destinatarioApellido].where((s) => s != null && s.isNotEmpty).join(' ');

  factory MensajeModel.fromJson(
    Map<String, dynamic> json, {
    bool enviado = false,
  }) =>
      MensajeModel(
        idMensaje:  (json['id_mensaje'] ?? 0) as int,
        asunto:     json['asunto'] as String? ?? '',
        // GET /:id devuelve 'contenido', listado no lo incluye
        contenido:  json['contenido'] as String? ?? '',
        leido:      (json['leido'] ?? 0) == 1 || json['leido'] == true,
        guardado:   (json['guardado'] ?? 0) == 1 || json['guardado'] == true,
        createdAt:  DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
        archivoAdjunto: json['archivo_adjunto'] as String?,
        esMio:      enviado,

        // FIX: backend inbox devuelve remitente_nombre/apellido
        // (NO nombre_remitente como estaba antes)
        remitenteNombre:    json['remitente_nombre'] as String?
                            ?? json['nombre_remitente'] as String?,
        remitenteApellido:  json['remitente_apellido'] as String?
                            ?? json['apellido_remitente'] as String?,
        remitenteFoto:      json['remitente_foto'] as String?,

        // FIX: backend sent devuelve destinatario_nombre/apellido
        destinatarioNombre:   json['destinatario_nombre'] as String?
                              ?? json['nombre_destinatario'] as String?,
        destinatarioApellido: json['destinatario_apellido'] as String?
                              ?? json['apellido_destinatario'] as String?,
      );
}