// lib/views/estudiante/tareas_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/tarea_controller.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class TareasView extends StatefulWidget {
  const TareasView({super.key});
  @override
  State<TareasView> createState() => _TareasViewState();
}

class _TareasViewState extends State<TareasView> {
  String? _filtroPrio;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<TareaController>().fetchTareas());
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<TareaController>();
    final tareas = _filtroPrio == null
        ? ctrl.tareas
        : ctrl.tareas.where((t) => t.prioridad == _filtroPrio).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Tareas')),
      body: Column(
        children: [
          // Filtros
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _Chip(label: 'Todas',     sel: _filtroPrio == null,    onTap: () => setState(() => _filtroPrio = null)),
                  _Chip(label: '🔴 Urgente', sel: _filtroPrio == 'alta',  onTap: () => setState(() => _filtroPrio = 'alta'),  color: AppTheme.prioAlta),
                  _Chip(label: '🟠 Media',   sel: _filtroPrio == 'media', onTap: () => setState(() => _filtroPrio = 'media'), color: AppTheme.prioMedia),
                  _Chip(label: '🟢 Normal',  sel: _filtroPrio == 'baja',  onTap: () => setState(() => _filtroPrio = 'baja'),  color: AppTheme.prioBaja),
                ],
              ),
            ),
          ),
          Expanded(
            child: ctrl.loading
                ? const Center(child: CircularProgressIndicator())
                : tareas.isEmpty
                    ? const EmptyState(icon: Icons.task_alt, message: 'Sin tareas en esta categoría')
                    : RefreshIndicator(
                        onRefresh: () => ctrl.fetchTareas(prioridad: _filtroPrio),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: tareas.length,
                          itemBuilder: (ctx, i) => TareaCard(
                            tarea: tareas[i],
                            onTap: () => _showDetalleTarea(ctx, tareas[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
  void _showDetalleTarea(BuildContext context, dynamic tarea) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _TareaDetalleSheet(tarea: tarea),
    );
  }

}

class _Chip extends StatelessWidget {
  final String label;
  final bool sel;
  final VoidCallback onTap;
  final Color? color;
  const _Chip({required this.label, required this.sel, required this.onTap, this.color});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: onTap,
          child: Chip(
            label: Text(label, style: TextStyle(
                fontSize: 12,
                color: sel ? Colors.white : (color ?? AppTheme.textMid))),
            backgroundColor: sel ? (color ?? AppTheme.primaryBlue) : Colors.white,
            side: BorderSide(color: color ?? AppTheme.primaryBlue),
          ),
        ),
      );
}

// ── Bottom sheet detalle de tarea ─────────────────────────
class _TareaDetalleSheet extends StatelessWidget {
  final dynamic tarea;
  const _TareaDetalleSheet({required this.tarea});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(tarea.prioridad as String?);
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      maxChildSize: 0.9,
      minChildSize: 0.35,
      expand: false,
      builder: (_, scroll) => Column(
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
                color: AppTheme.dividerGray, borderRadius: BorderRadius.circular(2)),
          ),
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                // Prioridad badge
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: color, borderRadius: BorderRadius.circular(6)),
                    child: Text(
                      AppTheme.priorityLabel(tarea.prioridad as String?),
                      style: const TextStyle(color: Colors.white, fontSize: 11,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(tarea.materia as String? ?? '',
                      style: const TextStyle(color: AppTheme.textMid, fontSize: 13)),
                ]),
                const SizedBox(height: 10),
                // Título
                Text(tarea.titulo as String? ?? '',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                        color: AppTheme.primaryBlueDark)),
                const SizedBox(height: 8),
                // Descripción
                if ((tarea.descripcion as String? ?? '').isNotEmpty) ...[
                  const Divider(),
                  Text(tarea.descripcion as String,
                      style: const TextStyle(fontSize: 14,
                          color: AppTheme.textMid, height: 1.5)),
                  const SizedBox(height: 12),
                ],
                // Detalles
                _DetalleRow(icon: Icons.school_outlined,
                    label: 'Curso', valor: tarea.nombreCurso as String? ?? '—'),
                if (tarea.fechaEntrega != null)
                  _DetalleRow(
                    icon: Icons.calendar_today,
                    label: 'Fecha entrega',
                    valor: '${(tarea.fechaEntrega as DateTime).day}/'
                        '${(tarea.fechaEntrega as DateTime).month}/'
                        '${(tarea.fechaEntrega as DateTime).year}',
                    valorColor: (tarea.vencida as bool? ?? false)
                        ? AppTheme.alertRed : null,
                  ),
                if (tarea.puntajeMax != null)
                  _DetalleRow(icon: Icons.star_outline,
                      label: 'Puntaje', valor: '${tarea.puntajeMax}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetalleRow extends StatelessWidget {
  final IconData icon;
  final String   label, valor;
  final Color?   valorColor;
  const _DetalleRow({required this.icon, required this.label,
      required this.valor, this.valorColor});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Icon(icon, size: 16, color: AppTheme.primaryBlue),
      const SizedBox(width: 10),
      Text('$label: ', style: const TextStyle(
          fontSize: 13, color: AppTheme.textMid)),
      Text(valor, style: TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600,
          color: valorColor ?? AppTheme.textDark)),
    ]),
  );
}