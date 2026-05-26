// lib/views/acudiente/agenda_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../controllers/agenda_controller.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class AgendaView extends StatefulWidget {
  const AgendaView({super.key});
  @override
  State<AgendaView> createState() => _AgendaViewState();
}

class _AgendaViewState extends State<AgendaView> {
  DateTime _focusedDay  = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<AgendaController>().fetchAgenda());
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AgendaController>();

    // Eventos del día seleccionado
    final itemsDia = _selectedDay == null
        ? <AgendaItem>[]
        : ctrl.items.where((it) {
            if (it.fecha == null) return false;
            return isSameDay(it.fecha, _selectedDay);
          }).toList();

    // Días con eventos para marcar en calendario
    final eventDays = <DateTime>{
      for (final it in ctrl.items)
        if (it.fecha != null)
          DateTime(it.fecha!.year, it.fecha!.month, it.fecha!.day)
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Agenda'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ctrl.fetchAgenda(),
          ),
        ],
      ),
      body: ctrl.loading && ctrl.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Calendario
                TableCalendar(
                  locale: 'es_ES',
                  firstDay: DateTime.utc(2026, 1, 1),
                  lastDay: DateTime.utc(2026, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
                  eventLoader: (day) {
                    final key = DateTime(day.year, day.month, day.day);
                    return eventDays.contains(key) ? ['evento'] : [];
                  },
                  onDaySelected: (selected, focused) {
                    setState(() {
                      _selectedDay  = selected;
                      _focusedDay   = focused;
                    });
                  },
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: AppTheme.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: const BoxDecoration(
                      color: AppTheme.alertRed,
                      shape: BoxShape.circle,
                    ),
                    weekendTextStyle: const TextStyle(color: AppTheme.alertRed),
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),

                const Divider(height: 1),

                // Fecha seleccionada
                if (_selectedDay != null)
                  Container(
                    width: double.infinity,
                    color: AppTheme.primaryBlue.withOpacity(0.06),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      DateFormat('EEEE, d \'de\' MMMM', 'es').format(_selectedDay!).toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),

                // Items del día
                Expanded(
                  child: itemsDia.isEmpty
                      ? const EmptyState(
                          icon: Icons.event_available,
                          message: 'Sin eventos este día')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: itemsDia.length,
                          itemBuilder: (ctx, i) {
                            final item = itemsDia[i];
                            return _AgendaItemTile(item: item);
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _AgendaItemTile extends StatelessWidget {
  final AgendaItem item;
  const _AgendaItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(item.prioridad);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(_icon(item.tipo), color: color, size: 20),
        ),
        title: Text(item.titulo,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: item.subtitulo != null
            ? Text(item.subtitulo!, style: const TextStyle(fontSize: 12))
            : null,
        trailing: _PriorityDot(prioridad: item.prioridad),
      ),
    );
  }

  IconData _icon(String tipo) {
    switch (tipo) {
      case 'aviso':     return Icons.campaign;
      case 'tarea':     return Icons.assignment;
      case 'actividad': return Icons.event;
      default:          return Icons.circle;
    }
  }
}

class _PriorityDot extends StatelessWidget {
  final String prioridad;
  const _PriorityDot({required this.prioridad});
  @override
  Widget build(BuildContext context) => Container(
        width: 10, height: 10,
        decoration: BoxDecoration(
          color: AppTheme.priorityColor(prioridad),
          shape: BoxShape.circle,
        ),
      );
}
