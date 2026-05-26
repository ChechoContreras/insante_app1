// lib/utils/constants.dart

class AppConstants {
  // ── API ───────────────────────────────────────────────
  static const String baseUrl = 'http://134.33.64.14:3000/api/v1';
  // Para dispositivo físico usar IP local: 'http://192.168.x.x:3000/api/v1'

  // ── Auth ──────────────────────────────────────────────
  static const String authLogin    = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authRefresh  = '/auth/refresh';
  static const String authLogout   = '/auth/logout';

  // ── Usuarios ──────────────────────────────────────────
  static const String usuariosMe        = '/usuarios/me';
  static const String usuariosMePass    = '/usuarios/me/password';
  static const String usuariosMeFcm     = '/usuarios/me/fcm';
  static const String usuariosVincular  = '/usuarios/vincular-acudiente';

  // ── Módulos principales ───────────────────────────────
  static const String avisos      = '/avisos';
  static const String tareas      = '/tareas';
  static const String actividades = '/actividades';
  static const String mensajes    = '/mensajes';
  static const String cursos      = '/cursos';
  static const String categorias  = '/categorias';

  // ── Agenda ────────────────────────────────────────────
  static const String agenda           = '/agenda';
  static const String agendaPendientes = '/agenda/pendientes'; // ← FALTABA

  // ── Notificaciones ────────────────────────────────────
  static const String notif               = '/notificaciones';
  static const String notifLeerTodas      = '/notificaciones/leer-todas';
  static const String notifRecordatorios  = '/notificaciones/recordatorios';

  // ── Mensajes sub-rutas ────────────────────────────────
  static const String mensajesInbox    = '/mensajes/inbox';
  static const String mensajesEnviados = '/mensajes/enviados';
  static const String mensajesGuardados = '/mensajes/guardados';
  static const String mensajesNoLeidos = '/mensajes/no-leidos';

  // ── Prefs keys ────────────────────────────────────────
  static const String prefToken        = 'access_token';
  static const String prefRefreshToken = 'refresh_token';
  static const String prefUser         = 'user_data';

  // ── App ───────────────────────────────────────────────
  static const String appName         = 'Plataforma Pedagógica';
  static const String appSubtitle     = 'INSANTE · Somos todos';
  static const String institutionName = 'Instituto Santa Teresita';
}

class AppRouteNames {
  // FIX: rutas reales del GoRouter (AppRoutes en routes.dart)
  static const String login          = '/login';
  static const String perfil         = '/perfil';
  static const String notificaciones = '/notificaciones';

  // Acudiente
  static const String homeAcudiente  = '/acudiente';
  static const String avisos         = '/acudiente/avisos';
  static const String agenda         = '/acudiente/agenda';
  static const String pendientes     = '/acudiente/pendientes';

  // Docente
  static const String homeDocente    = '/docente';
  static const String publicarAviso  = '/docente/publicar';
  static const String confirmaciones = '/docente/confirmaciones';

  // Estudiante
  static const String homeEstudiante = '/estudiante';
  static const String tareas         = '/estudiante/tareas';

  // Admin
  static const String homeAdmin      = '/admin';
  static const String eventos        = '/admin/eventos';

  // Vistas adicionales
  static const String misEstudiantes  = '/acudiente/mis-estudiantes';
  static const String publicarTarea   = '/docente/publicar-tarea';
  static const String misCursos       = '/docente/mis-cursos';
  static const String misCursosEst    = '/estudiante/mis-cursos';
  static const String actividadesView = '/actividades';
}