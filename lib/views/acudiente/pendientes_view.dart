// lib/views/acudiente/pendientes_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/agenda_controller.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class PendientesView extends StatefulWidget {
  const PendientesView({super.key});
  @override
  State<PendientesView> createState() => _PendientesViewState();
}

class _PendientesViewState extends State<PendientesView>
    with SingleTickerProviderStateMixin {
  late TabController _tc;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<AgendaController>().fetchPendientes());
  }

  @override
  void dispose() { _tc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final ctrl       = context.watch<AgendaController>();
    final pendientes = ctrl.pendientes;

    // Separar por tipo
    final avisos   = pendientes.where((p) => p['tipo'] == 'aviso').toList();
    final tareas   = pendientes.where((p) => p['tipo'] == 'tarea').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pendientes'),
        bottom: TabBar(
          controller: _tc,
          labelColor: AppTheme.accentYellow,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppTheme.accentYellow,
          tabs: [
            Tab(
              icon: const Icon(Icons.campaign_outlined, size: 18),
              text: 'Avisos (${avisos.length})',
            ),
            Tab(
              icon: const Icon(Icons.assignment_outlined, size: 18),
              text: 'Tareas (${tareas.length})',
            ),
          ],
        ),
      ),
      body: ctrl.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => ctrl.fetchPendientes(),
              child: TabBarView(
                controller: _tc,
                children: [
                  // ── Tab Avisos pendientes ──────────────
                  avisos.isEmpty
                      ? const EmptyState(
                          icon: Icons.campaign_outlined,
                          message: '¡Sin avisos pendientes!\nEstás al día.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: avisos.length,
                          itemBuilder: (ctx, i) =>
                              _PendienteCard(item: avisos[i], ctrl: ctrl),
                        ),

                  // ── Tab Tareas pendientes ──────────────
                  tareas.isEmpty
                      ? const EmptyState(
                          icon: Icons.task_alt,
                          message: '¡Sin tareas pendientes!\nMuy bien.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: tareas.length,
                          itemBuilder: (ctx, i) =>
                              _PendienteCard(item: tareas[i], ctrl: ctrl),
                        ),
                ],
              ),
            ),
    );
  }
}

// ── Tarjeta de ítem pendiente ──────────────────────────────
class _PendienteCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final AgendaController     ctrl;
  const _PendienteCard({required this.item, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final tipo         = item['tipo'] as String? ?? '';
    final titulo       = item['titulo'] as String? ?? '';
    final rawFecha     = item['fecha_limite'];
    final fecha        = rawFecha != null
        ? DateTime.tryParse(rawFecha.toString())
        : null;
    final diasRestantes = item['dias_restantes'] as int?;
    final id           = item['id_pendiente'] as int? ?? 0;

    final esUrgente  = diasRestantes != null && diasRestantes <= 1;
    final colorFecha = esUrgente
        ? AppTheme.alertRed
        : (diasRestantes != null && diasRestantes <= 3
            ? AppTheme.alertOrange
            : AppTheme.successGreen);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          // Ícono tipo
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _tipoColor(tipo).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_tipoIcon(tipo), color: _tipoColor(tipo), size: 22),
          ),
          const SizedBox(width: 12),

          // Contenido
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              if (fecha != null) ...[
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.schedule, size: 12, color: colorFecha),
                  const SizedBox(width: 4),
                  Text(
                    diasRestantes == 0
                        ? '¡Hoy!'
                        : diasRestantes == 1
                            ? '¡Mañana!'
                            : 'Vence: ${DateFormat('d MMM', 'es').format(fecha)}',
                    style: TextStyle(fontSize: 11,
                        color: colorFecha, fontWeight: FontWeight.w600),
                  ),
                ]),
              ],
            ],
          )),

          // Botón completar
          IconButton(
            icon: const Icon(Icons.check_circle_outline,
                color: AppTheme.successGreen, size: 26),
            tooltip: 'Marcar completado',
            onPressed: () {
              ctrl.completarPendiente(id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Marcado como completado'),
                  backgroundColor: AppTheme.successGreen,
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ]),
      ),
    );
  }

  Color _tipoColor(String tipo) => switch (tipo) {
    'aviso'     => AppTheme.primaryBlue,
    'tarea'     => AppTheme.alertOrange,
    'actividad' => AppTheme.successGreen,
    _           => AppTheme.textMid,
  };

  IconData _tipoIcon(String tipo) => switch (tipo) {
    'aviso'     => Icons.campaign_outlined,
    'tarea'     => Icons.assignment_outlined,
    'actividad' => Icons.event_outlined,
    _           => Icons.circle_outlined,
  };
}