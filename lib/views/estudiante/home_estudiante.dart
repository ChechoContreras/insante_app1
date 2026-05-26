// lib/views/estudiante/home_estudiante.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/tarea_controller.dart';
import '../../controllers/aviso_controller.dart';
import '../../models/tarea_model.dart';
import '../../utils/theme.dart';
import '../../utils/constants.dart';
import '../shared/widgets.dart';
import 'mis_cursos_estudiante_view.dart';

class HomeEstudiante extends StatefulWidget {
  const HomeEstudiante({super.key});
  @override
  State<HomeEstudiante> createState() => _HomeEstudianteState();
}

class _HomeEstudianteState extends State<HomeEstudiante> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TareaController>().fetchTareas();
      context.read<AvisoController>().fetchAvisos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portal Estudiante'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(AppRouteNames.notificaciones),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => context.push(AppRouteNames.perfil),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.accentYellow,
                child: Text(
                  user?.nombre.isNotEmpty == true
                      ? user!.nombre[0].toUpperCase() : 'E',
                  style: const TextStyle(color: AppTheme.primaryBlueDark,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: const [
        _TabResumenEst(), _TabTareasEst(), _TabAvisosEst(), _TabPerfilEst(),
      ]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment), label: 'Tareas'),
          BottomNavigationBarItem(icon: Icon(Icons.campaign_outlined),
              activeIcon: Icon(Icons.campaign), label: 'Avisos'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

// ── Tab Resumen ───────────────────────────────────────────
class _TabResumenEst extends StatelessWidget {
  const _TabResumenEst();
  @override
  Widget build(BuildContext context) {
    final user   = context.watch<AuthController>().currentUser;
    final tareas = context.watch<TareaController>();
    return RefreshIndicator(
      onRefresh: () async {
        await context.read<TareaController>().fetchTareas();
        await context.read<AvisoController>().fetchAvisos();
      },
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppTheme.primaryBlueDark, AppTheme.primaryBlueMid]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            CircleAvatar(
              radius: 28, backgroundColor: AppTheme.accentYellow,
              child: Text(user?.nombre.isNotEmpty == true
                  ? user!.nombre[0].toUpperCase() : 'E',
                  style: const TextStyle(fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlueDark)),
            ),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user?.nombreCompleto ?? '', style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700,
                  fontSize: 16)),
              const Text('Estudiante INSANTE', style: TextStyle(
                  color: AppTheme.accentYellow, fontSize: 12)),
            ]),
          ]),
        ),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: _MiniStat(
            icon: Icons.assignment_late, label: 'Urgentes',
            valor: '${tareas.pendientes.where((t) => t.prioridad == "alta").length}',
            color: AppTheme.prioAlta)),
          const SizedBox(width: 10),
          Expanded(child: _MiniStat(
            icon: Icons.assignment, label: 'Pendientes',
            valor: '${tareas.pendientes.length}',
            color: AppTheme.primaryBlue)),
          const SizedBox(width: 10),
          Expanded(child: _MiniStat(
            icon: Icons.assignment_turned_in, label: 'Vencidas',
            valor: '${tareas.tareas.where((t) => t.vencida).length}',
            color: AppTheme.textLight)),
        ]),
        const SizedBox(height: 20),
        const Text('Próximas entregas', style: TextStyle(
            fontWeight: FontWeight.w700, fontSize: 15,
            color: AppTheme.primaryBlue)),
        const SizedBox(height: 8),
        if (tareas.pendientes.isEmpty)
          const EmptyState(icon: Icons.task_alt, message: '¡Sin tareas pendientes!')
        else
          ...tareas.pendientes.take(3).map((t) => TareaCard(
            tarea: t,
            onTap: () => _TareaDetalleSheet.mostrar(context, t),
          )),
        if (tareas.pendientes.length > 3)
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.list_alt, size: 16),
            label: Text('Ver todas (${tareas.pendientes.length})'),
          ),
      ]),
    );
  }
}

// ── Tab Tareas con filtros ────────────────────────────────
class _TabTareasEst extends StatefulWidget {
  const _TabTareasEst();
  @override
  State<_TabTareasEst> createState() => _TabTareasEstState();
}

class _TabTareasEstState extends State<_TabTareasEst> {
  String? _filtroPrio;
  bool    _soloVencidas = false;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<TareaController>();
    var tareas = ctrl.tareas;
    if (_filtroPrio != null) tareas = tareas.where((t) => t.prioridad == _filtroPrio).toList();
    if (_soloVencidas) tareas = tareas.where((t) => t.vencida).toList();

    return Column(children: [
      Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _FiltroChip(label: 'Todas', sel: _filtroPrio == null && !_soloVencidas,
                onTap: () => setState(() { _filtroPrio = null; _soloVencidas = false; })),
            const SizedBox(width: 8),
            _FiltroChip(label: '🔴 Urgente', sel: _filtroPrio == 'alta',
                color: AppTheme.prioAlta,
                onTap: () => setState(() { _filtroPrio = 'alta'; _soloVencidas = false; })),
            const SizedBox(width: 8),
            _FiltroChip(label: '🟠 Media', sel: _filtroPrio == 'media',
                color: AppTheme.prioMedia,
                onTap: () => setState(() { _filtroPrio = 'media'; _soloVencidas = false; })),
            const SizedBox(width: 8),
            _FiltroChip(label: '🟢 Normal', sel: _filtroPrio == 'baja',
                color: AppTheme.prioBaja,
                onTap: () => setState(() { _filtroPrio = 'baja'; _soloVencidas = false; })),
            const SizedBox(width: 8),
            _FiltroChip(label: '⏰ Vencidas', sel: _soloVencidas,
                color: AppTheme.textLight,
                onTap: () => setState(() { _filtroPrio = null; _soloVencidas = !_soloVencidas; })),
          ]),
        ),
      ),
      const Divider(height: 1),
      if (tareas.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(children: [
            Text('${tareas.length} tarea${tareas.length == 1 ? '' : 's'}',
                style: const TextStyle(fontSize: 12, color: AppTheme.textMid,
                    fontWeight: FontWeight.w500)),
          ]),
        ),
      Expanded(
        child: ctrl.loading
            ? const Center(child: CircularProgressIndicator())
            : tareas.isEmpty
                ? EmptyState(
                    icon: _filtroPrio != null || _soloVencidas
                        ? Icons.filter_list_off : Icons.assignment_outlined,
                    message: _filtroPrio != null || _soloVencidas
                        ? 'Sin tareas con ese filtro' : 'Sin tareas asignadas')
                : RefreshIndicator(
                    onRefresh: () => ctrl.fetchTareas(),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      itemCount: tareas.length,
                      itemBuilder: (ctx, i) => TareaCard(
                        tarea: tareas[i],
                        onTap: () => _TareaDetalleSheet.mostrar(ctx, tareas[i]),
                      ),
                    ),
                  ),
      ),
    ]);
  }
}

// ── Tab Avisos con confirmar lectura ──────────────────────
class _TabAvisosEst extends StatelessWidget {
  const _TabAvisosEst();
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AvisoController>();
    return RefreshIndicator(
      onRefresh: () => ctrl.fetchAvisos(),
      child: ctrl.loading && ctrl.avisos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ctrl.avisos.isEmpty
              ? const EmptyState(icon: Icons.campaign_outlined,
                  message: 'Sin avisos disponibles')
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: ctrl.avisos.length,
                  itemBuilder: (ctx, i) {
                    final aviso = ctrl.avisos[i];
                    return AvisoCard(
                      aviso: aviso,
                      onConfirmar: aviso.requiereConfirmacion && !aviso.confirmado
                          ? () async {
                              final ok = await ctrl.confirmarLectura(aviso.idAviso);
                              if (ctx.mounted && ok) {
                                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                                  content: Text('Lectura confirmada ✓'),
                                  backgroundColor: AppTheme.successGreen,
                                  duration: Duration(seconds: 2),
                                ));
                              }
                            }
                          : null,
                    );
                  },
                ),
    );
  }
}

// ── Tab Perfil ────────────────────────────────────────────
class _TabPerfilEst extends StatelessWidget {
  const _TabPerfilEst();
  @override
  Widget build(BuildContext context) => ListView(children: [
    const SizedBox(height: 16),
    ListTile(
      leading: const Icon(Icons.person, color: AppTheme.primaryBlue),
      title: const Text('Mi Perfil'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(AppRouteNames.perfil),
    ),
    ListTile(
      leading: const Icon(Icons.notifications_outlined, color: AppTheme.primaryBlue),
      title: const Text('Mis notificaciones'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(AppRouteNames.notificaciones),
    ),
    ListTile(
      leading: const Icon(Icons.school_outlined, color: AppTheme.primaryBlueMid),
      title: const Text('Mis cursos y docentes'),
      subtitle: const Text('Ver materias y profesores'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => const MisCursosEstudianteView())),
    ),
    const Divider(),
    ListTile(
      leading: const Icon(Icons.logout, color: AppTheme.alertRed),
      title: const Text('Cerrar sesión',
          style: TextStyle(color: AppTheme.alertRed)),
      onTap: () async {
        await context.read<AuthController>().logout();
        if (context.mounted) context.go(AppRouteNames.login);
      },
    ),
  ]);
}

// ── Detalle de tarea ──────────────────────────────────────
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
    final fmt   = DateFormat('d MMM yyyy', 'es');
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
                decoration: BoxDecoration(color: color,
                    borderRadius: BorderRadius.circular(6)),
                child: Text(AppTheme.priorityLabel(tarea.prioridad),
                    style: const TextStyle(color: Colors.white,
                        fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Text(tarea.materia, style: const TextStyle(
                  color: AppTheme.textMid, fontSize: 13)),
              const Spacer(),
              if (tarea.vencida)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.alertRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.alertRed.withOpacity(0.4)),
                  ),
                  child: const Text('VENCIDA', style: TextStyle(
                      color: AppTheme.alertRed, fontSize: 10,
                      fontWeight: FontWeight.w800)),
                ),
            ]),
            const SizedBox(height: 10),
            Text(tarea.titulo, style: const TextStyle(fontSize: 18,
                fontWeight: FontWeight.w800, color: AppTheme.primaryBlueDark)),
            if ((tarea.descripcion ?? '').isNotEmpty) ...[
              const Divider(height: 20),
              Text(tarea.descripcion!, style: const TextStyle(
                  fontSize: 14, color: AppTheme.textMid, height: 1.6)),
              const SizedBox(height: 12),
            ],
            _InfoRow(icon: Icons.school_outlined, label: 'Curso',
                valor: tarea.nombreCurso),
            _InfoRow(icon: Icons.person_outlined, label: 'Docente',
                valor: tarea.nombreDocente),
            if (tarea.fechaEntrega != null)
              _InfoRow(icon: Icons.calendar_today, label: 'Fecha entrega',
                  valor: fmt.format(tarea.fechaEntrega!),
                  valorColor: tarea.vencida ? AppTheme.alertRed : null),
            if (tarea.diasRestantes != null && !tarea.vencida)
              _InfoRow(icon: Icons.timer_outlined, label: 'Tiempo restante',
                  valor: tarea.diasRestantes == 0
                      ? 'Hoy es el último día'
                      : '${tarea.diasRestantes} días',
                  valorColor: (tarea.diasRestantes ?? 99) <= 2
                      ? AppTheme.alertOrange : AppTheme.successGreen),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar')),
          ],
        )),
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon; final String label, valor; final Color? valorColor;
  const _InfoRow({required this.icon, required this.label,
      required this.valor, this.valorColor});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Icon(icon, size: 16, color: AppTheme.primaryBlue),
      const SizedBox(width: 10),
      Text('$label: ', style: const TextStyle(fontSize: 13, color: AppTheme.textMid)),
      Expanded(child: Text(valor, style: TextStyle(fontSize: 13,
          fontWeight: FontWeight.w600, color: valorColor ?? AppTheme.textDark))),
    ]),
  );
}

class _MiniStat extends StatelessWidget {
  final IconData icon; final String label, valor; final Color color;
  const _MiniStat({required this.icon, required this.label,
      required this.valor, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    decoration: BoxDecoration(color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2))),
    child: Column(children: [
      Icon(icon, color: color, size: 22),
      const SizedBox(height: 4),
      Text(valor, style: TextStyle(fontSize: 20,
          fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMid),
          textAlign: TextAlign.center),
    ]),
  );
}

class _FiltroChip extends StatelessWidget {
  final String label; final bool sel; final Color? color; final VoidCallback onTap;
  const _FiltroChip({required this.label, required this.sel,
      required this.onTap, this.color});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: sel ? (color ?? AppTheme.primaryBlue) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: sel
            ? (color ?? AppTheme.primaryBlue) : AppTheme.dividerGray),
      ),
      child: Text(label, style: TextStyle(fontSize: 12,
          fontWeight: FontWeight.w600,
          color: sel ? Colors.white : (color ?? AppTheme.textMid))),
    ),
  );
}