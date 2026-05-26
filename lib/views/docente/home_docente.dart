// lib/views/docente/home_docente.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/aviso_controller.dart';
import '../../controllers/tarea_controller.dart';
import '../../utils/theme.dart';
import '../../utils/routes.dart';
import '../shared/widgets.dart';
import '../../models/tarea_model.dart';
import 'publicar_tarea.dart';
import 'mis_cursos_view.dart';
import '../shared/actividades_view.dart';

class HomeDocente extends StatefulWidget {
  const HomeDocente({super.key});
  @override
  State<HomeDocente> createState() => _HomeDocenteState();
}

class _HomeDocenteState extends State<HomeDocente> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AvisoController>().fetchAvisos();
      context.read<TareaController>().fetchTareas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Docente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(AppRoutes.notificaciones),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => context.push(AppRoutes.perfil),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.accentYellow,
                child: Text(
                  user?.nombre.isNotEmpty == true ? user!.nombre[0].toUpperCase() : 'D',
                  style: const TextStyle(color: AppTheme.primaryBlueDark, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [_TabResumen(), _TabMisAvisos(), _TabMisTareas(), _TabPerfilDoc()],
      ),
      floatingActionButton: _tab == 1
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.publicarAviso),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo aviso'),
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
            )
          : _tab == 2
              ? FloatingActionButton.extended(
                  onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PublicarTareaView())),
                  icon: const Icon(Icons.add),
                  label: const Text('Nueva tarea'),
                  backgroundColor: AppTheme.alertOrange,
                  foregroundColor: Colors.white,
                )
              : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.campaign_outlined),   activeIcon: Icon(Icons.campaign),   label: 'Mis avisos'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined), activeIcon: Icon(Icons.assignment), label: 'Tareas'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline),      activeIcon: Icon(Icons.person),     label: 'Perfil'),
        ],
      ),
    );
  }
}

// ── Tab resumen docente ───────────────────────────────────
class _TabResumen extends StatelessWidget {
  const _TabResumen();
  @override
  Widget build(BuildContext context) {
    final avisos = context.watch<AvisoController>().avisos;
    final tareas = context.watch<TareaController>().tareas;
    final user   = context.watch<AuthController>().currentUser;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header saludo
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryBlueDark, AppTheme.primaryBlueMid],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hola, ${user?.nombre ?? 'Docente'} 👋',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const Text('Panel de gestión académica',
                  style: TextStyle(color: AppTheme.accentYellow, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Estadísticas rápidas
        Row(
          children: [
            Expanded(child: _StatCard(
              icon: Icons.campaign, label: 'Avisos publicados',
              valor: '${avisos.length}', color: AppTheme.primaryBlue)),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(
              icon: Icons.assignment, label: 'Tareas activas',
              valor: '${tareas.length}', color: AppTheme.alertOrange)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatCard(
              icon: Icons.people_outline, label: 'Cursos asignados',
              valor: '—', color: AppTheme.successGreen)),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(
              icon: Icons.check_circle_outline, label: 'Confirmaciones pendientes',
              valor: '${avisos.where((a) => a.requiereConfirmacion).length}',
              color: AppTheme.alertRed)),
          ],
        ),
        const SizedBox(height: 20),

        // Acciones rápidas
        const Text('Acciones rápidas',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppTheme.primaryBlue)),
        const SizedBox(height: 10),
        _ActionTile(
          icon: Icons.campaign,
          label: 'Publicar nuevo aviso',
          color: AppTheme.primaryBlue,
          onTap: () => context.push(AppRoutes.publicarAviso),
        ),
        _ActionTile(
          icon: Icons.how_to_reg,
          label: 'Ver confirmaciones de lectura',
          color: AppTheme.successGreen,
          onTap: () => context.push(AppRoutes.confirmaciones),
        ),
        _ActionTile(
          icon: Icons.assignment_add,
          label: 'Publicar nueva tarea',
          color: AppTheme.alertOrange,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const PublicarTareaView())),
        ),
        _ActionTile(
          icon: Icons.people_outline,
          label: 'Mis cursos y estudiantes',
          color: AppTheme.primaryBlueMid,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const MisCursosView())),
        ),
        _ActionTile(
          icon: Icons.event_outlined,
          label: 'Ver actividades académicas',
          color: AppTheme.alertOrange,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ActividadesView())),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label, valor;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.valor, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(valor, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMid)),
          ],
        ),
      );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          trailing: const Icon(Icons.chevron_right, color: AppTheme.textLight),
          onTap: onTap,
        ),
      );
}

// ── Tab mis avisos ────────────────────────────────────────
class _TabMisAvisos extends StatelessWidget {
  const _TabMisAvisos();
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AvisoController>();
    return RefreshIndicator(
      onRefresh: () => ctrl.fetchAvisos(),
      child: ctrl.avisos.isEmpty
          ? const EmptyState(icon: Icons.campaign_outlined, message: 'Sin avisos publicados')
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: ctrl.avisos.length,
              itemBuilder: (ctx, i) => AvisoCard(
                aviso: ctrl.avisos[i],
                onTap: () => context.push(AppRoutes.confirmaciones),
              ),
            ),
    );
  }
}

// ── Tab mis tareas ────────────────────────────────────────
class _TabMisTareas extends StatelessWidget {
  const _TabMisTareas();
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<TareaController>();
    return RefreshIndicator(
      onRefresh: () => ctrl.fetchTareas(),
      child: ctrl.tareas.isEmpty
          ? const EmptyState(icon: Icons.assignment_outlined, message: 'Sin tareas publicadas')
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: ctrl.tareas.length,
              itemBuilder: (ctx, i) => TareaCard(
                tarea: ctrl.tareas[i],
                onTap: () => _TareaDetalleSheet.mostrar(context, ctrl.tareas[i]),
              ),
            ),
    );
  }
}

// ── Tab perfil docente ────────────────────────────────────
class _TabPerfilDoc extends StatelessWidget {
  const _TabPerfilDoc();
  @override
  Widget build(BuildContext context) => ListView(
        children: [
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.person, color: AppTheme.primaryBlue),
            title: const Text('Mi Perfil'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.perfil),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.alertRed),
            title: const Text('Cerrar sesión', style: TextStyle(color: AppTheme.alertRed)),
            onTap: () async {
              await context.read<AuthController>().logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      );
}

// ── Sheet detalle de tarea para docente ──────────────────
class _TareaDetalleSheet extends StatelessWidget {
  final TareaModel tarea;
  const _TareaDetalleSheet({required this.tarea});

  static void mostrar(BuildContext context, TareaModel t) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _TareaDetalleSheet(tarea: t),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(tarea.prioridad);
    return DraggableScrollableSheet(
      initialChildSize: 0.6, maxChildSize: 0.92, minChildSize: 0.35,
      expand: false,
      builder: (_, scroll) => Column(children: [
        Container(width: 40, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: AppTheme.dividerGray,
                borderRadius: BorderRadius.circular(2))),
        Expanded(child: ListView(controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
                child: Text(AppTheme.priorityLabel(tarea.prioridad),
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Text(tarea.materia, style: const TextStyle(color: AppTheme.textMid, fontSize: 13)),
            ]),
            const SizedBox(height: 10),
            Text(tarea.titulo, style: const TextStyle(fontSize: 18,
                fontWeight: FontWeight.w800, color: AppTheme.primaryBlueDark)),
            if ((tarea.descripcion ?? '').isNotEmpty) ...[
              const Divider(height: 20),
              Text(tarea.descripcion!, style: const TextStyle(
                  fontSize: 14, color: AppTheme.textMid, height: 1.6)),
            ],
            const SizedBox(height: 12),
            _Row(icon: Icons.school_outlined, label: 'Curso', valor: tarea.nombreCurso),
            if (tarea.fechaEntrega != null)
              _Row(icon: Icons.calendar_today, label: 'Entrega',
                  valor: '${tarea.fechaEntrega!.day}/${tarea.fechaEntrega!.month}/${tarea.fechaEntrega!.year}',
                  color: tarea.vencida ? AppTheme.alertRed : null),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                context.push(AppRoutes.confirmaciones);
              },
              icon: const Icon(Icons.how_to_reg_outlined),
              label: const Text('Ver confirmaciones de lectura'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar')),
          ],
        )),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon; final String label, valor; final Color? color;
  const _Row({required this.icon, required this.label, required this.valor, this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Icon(icon, size: 16, color: AppTheme.primaryBlue),
      const SizedBox(width: 10),
      Text('$label: ', style: const TextStyle(fontSize: 13, color: AppTheme.textMid)),
      Expanded(child: Text(valor, style: TextStyle(fontSize: 13,
          fontWeight: FontWeight.w600, color: color ?? AppTheme.textDark))),
    ]),
  );
}