// lib/utils/routes.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:insante_app/views/acudiente/mis_estudiantes_view.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../views/auth/login_view.dart';
import '../views/auth/registro_view.dart';
import '../views/acudiente/home_acudiente.dart';
import '../views/acudiente/agenda_view.dart';
import '../views/acudiente/avisos_view.dart';
import '../views/acudiente/pendientes_view.dart';
import '../views/docente/home_docente.dart';
import '../views/docente/publicar_aviso.dart';
import '../views/docente/confirmaciones_view.dart';
import '../views/estudiante/home_estudiante.dart';
import '../views/estudiante/mis_cursos_estudiante_view.dart';
import '../views/estudiante/tareas_view.dart';
import '../views/admin/home_admin.dart';
import '../views/admin/eventos_view.dart';
import '../views/shared/perfil_view.dart';
import '../views/shared/notificaciones_view.dart';
import '../views/shared/actividades_view.dart';
import '../views/docente/mis_cursos_view.dart';
import '../views/admin/publicar_aviso_admin.dart';

class AppRoutes {
  static const String login          = '/login';
  static const String registro       = '/registro';
  static const String homeAcudiente  = '/acudiente';
  static const String agenda         = '/acudiente/agenda';
  static const String avisos         = '/acudiente/avisos';
  static const String misEstudiantes = '/acudiente/mis-estudiantes';
  static const String pendientes     = '/acudiente/pendientes';
  static const String homeDocente    = '/docente';
  static const String publicarAviso  = '/docente/publicar';
  static const String confirmaciones = '/docente/confirmaciones';
  static const String homeEstudiante = '/estudiante';
  static const String tareas          = '/estudiante/tareas';
  static const String misCursosEst   = '/estudiante/mis-cursos';
  static const String homeAdmin      = '/admin';
  static const String eventos        = '/admin/eventos';
  static const String perfil          = '/perfil';
  static const String notificaciones  = '/notificaciones';
  static const String misCursos       = '/docente/mis-cursos';
  static const String publicarTarea   = '/docente/publicar-tarea';
  static const String actividadesView = '/actividades';

  static GoRouter router(BuildContext context) {
    final authCtrl = Provider.of<AuthController>(context, listen: false);

    return GoRouter(
      initialLocation: login,
      redirect: (ctx, state) {
        final isLoggedIn = authCtrl.isAuthenticated;
        final isLoginPage = state.matchedLocation == login ||
            state.matchedLocation == registro;
        if (!isLoggedIn && !isLoginPage) return login;
        if (isLoggedIn && isLoginPage) {
          return _homeForRole(authCtrl.currentUser?.rol);
        }
        return null;
      },
      routes: [
        GoRoute(path: login,          builder: (c, s) => const LoginView()),
        GoRoute(path: registro,       builder: (c, s) => const RegistroView()),
        GoRoute(path: homeAcudiente,  builder: (c, s) => const HomeAcudiente()),
        GoRoute(path: agenda,         builder: (c, s) => const AgendaView()),
        GoRoute(path: avisos,         builder: (c, s) => const AvisosView()),
        GoRoute(path: misEstudiantes, builder: (c, s) => const MisEstudiantesView()),
        GoRoute(path: pendientes,     builder: (c, s) => const PendientesView()),
        GoRoute(path: homeDocente,    builder: (c, s) => const HomeDocente()),
        GoRoute(path: publicarAviso,  builder: (c, s) => const PublicarAvisoView()),
        GoRoute(path: confirmaciones, builder: (c, s) => const ConfirmacionesView()),
        GoRoute(path: homeEstudiante, builder: (c, s) => const HomeEstudiante()),
        GoRoute(path: tareas,           builder: (c, s) => const TareasView()),
        GoRoute(path: misCursosEst,     builder: (c, s) => const MisCursosEstudianteView()),
        GoRoute(path: homeAdmin,      builder: (c, s) => const HomeAdmin()),
        GoRoute(path: eventos,        builder: (c, s) => const EventosView()),
        GoRoute(path: perfil,         builder: (c, s) => const PerfilView()),
        GoRoute(path: notificaciones,  builder: (c, s) => const NotificacionesView()),
        GoRoute(path: misCursos,       builder: (c, s) => const MisCursosView()),
        GoRoute(path: actividadesView, builder: (c, s) => const ActividadesView()),
      ],
    );
  }

  static String _homeForRole(String? rol) {
    switch (rol) {
      case 'acudiente':     return homeAcudiente;
      case 'docente':       return homeDocente;
      case 'estudiante':    return homeEstudiante;
      case 'administrador': return homeAdmin;
      default:              return login;
    }
  }
}