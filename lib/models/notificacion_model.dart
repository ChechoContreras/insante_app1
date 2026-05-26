// lib/models/notificacion_model.dart

class NotificacionModel {
  final int    idNotificacion; // BD: id_notif
  final String titulo;
  final String cuerpo;
  final String tipo;
  final bool   leida;
  final DateTime createdAt;
  final int?   idReferencia;  // BD: referencia_id

  const NotificacionModel({
    required this.idNotificacion,
    required this.titulo,
    required this.cuerpo,
    required this.tipo,
    required this.leida,
    required this.createdAt,
    this.idReferencia,
  });

  factory NotificacionModel.fromJson(Map<String, dynamic> json) =>
      NotificacionModel(
        // FIX: el backend devuelve "id_notif", no "id_notificacion"
        idNotificacion: (json['id_notif'] ?? json['id_notificacion'] ?? 0) as int,
        titulo:         json['titulo'] as String? ?? '',
        cuerpo:         json['cuerpo'] as String? ?? '',
        tipo:           json['tipo']   as String? ?? 'general',
        // FIX: "leida" es int 0/1 en MySQL
        leida:          (json['leida'] ?? 0) == 1 || json['leida'] == true,
        createdAt:      DateTime.tryParse(json['created_at'] as String? ?? '') ??
                        DateTime.now(),
        // FIX: campo real es "referencia_id", no "id_referencia"
        idReferencia:   (json['referencia_id'] ?? json['id_referencia']) as int?,
      );
}