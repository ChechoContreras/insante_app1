// lib/views/admin/eventos_view.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class EventosView extends StatefulWidget {
  const EventosView({super.key});
  @override
  State<EventosView> createState() => _EventosViewState();
}

class _EventosViewState extends State<EventosView> {
  List<Map<String, dynamic>> _actividades = [];
  bool    _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res  = await ApiService().get(AppConstants.actividades,
          queryParams: {'page': '1', 'limit': '50'});
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      setState(() { _actividades = list.cast<Map<String, dynamic>>(); _loading = false; });
    } catch (e) {
      setState(() { _loading = false; _error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const InsanteAppBar(title: 'Eventos institucionales'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirCrearEvento(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo evento'),
        backgroundColor: AppTheme.alertOrange,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.error_outline, size: 48, color: AppTheme.textLight),
                  const SizedBox(height: 12),
                  Text(_error!, textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textMid)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(onPressed: _load,
                      icon: const Icon(Icons.refresh), label: const Text('Reintentar')),
                ]))
              : _actividades.isEmpty
                  ? const EmptyState(icon: Icons.event_outlined,
                      message: 'Sin eventos programados\nToca + para crear uno')
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                        itemCount: _actividades.length,
                        itemBuilder: (ctx, i) => _EventoCard(
                          evento: _actividades[i],
                          onTap: () => _verDetalle(ctx, _actividades[i]),
                        ),
                      ),
                    ),
    );
  }

  void _verDetalle(BuildContext context, Map<String, dynamic> evento) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _EventoDetalleSheet(evento: evento),
    );
  }

  void _abrirCrearEvento(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _CrearEventoSheet(onCreado: _load),
    );
  }
}

// ── Tarjeta de evento ─────────────────────────────────────
class _EventoCard extends StatelessWidget {
  final Map<String, dynamic> evento;
  final VoidCallback onTap;
  const _EventoCard({required this.evento, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // FIX: el campo real del backend es "fecha", no "fecha_actividad"
    final rawFecha = evento['fecha'] ?? evento['fecha_inicio'] ?? evento['fecha_actividad'];
    final fecha = rawFecha != null ? DateTime.tryParse(rawFecha.toString()) : null;
    final tipo  = evento['tipo']?.toString() ?? '';
    final color = _tipoColor(tipo);
    final icon  = _tipoIcon(tipo);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(evento['titulo']?.toString() ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(_tipoLabel(tipo),
                    style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
                if (fecha != null)
                  Text(DateFormat('d MMM yyyy', 'es').format(fecha),
                      style: const TextStyle(fontSize: 11, color: AppTheme.textMid)),
              ],
            )),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Icon(Icons.chevron_right, color: AppTheme.textLight, size: 20),
              if (evento['es_global'] == 1 || evento['es_global'] == true)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('Global',
                      style: TextStyle(fontSize: 9, color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w700)),
                ),
            ]),
          ]),
        ),
      ),
    );
  }

  Color _tipoColor(String tipo) => switch (tipo) {
    'evaluacion' || 'examen'  => AppTheme.prioAlta,
    'evento' || 'izacion'     => AppTheme.primaryBlue,
    'excursion'               => AppTheme.successGreen,
    'reunion_padres'          => AppTheme.alertOrange,
    _                         => AppTheme.textMid,
  };

  IconData _tipoIcon(String tipo) => switch (tipo) {
    'evaluacion' || 'examen'  => Icons.quiz_outlined,
    'evento' || 'izacion'     => Icons.event_outlined,
    'excursion'               => Icons.directions_bus_outlined,
    'reunion_padres'          => Icons.people_outline,
    _                         => Icons.calendar_today_outlined,
  };

  String _tipoLabel(String tipo) => switch (tipo) {
    'evaluacion'    => 'Evaluación',
    'examen'        => 'Examen',
    'evento'        => 'Evento',
    'excursion'     => 'Excursión',
    'izacion'       => 'Ización',
    'reunion_padres'=> 'Reunión padres',
    _               => 'Otro',
  };
}

// ── Bottom sheet detalle de evento ────────────────────────
class _EventoDetalleSheet extends StatelessWidget {
  final Map<String, dynamic> evento;
  const _EventoDetalleSheet({required this.evento});

  @override
  Widget build(BuildContext context) {
    final rawFecha = evento['fecha'] ?? evento['fecha_inicio'] ?? evento['fecha_actividad'];
    final fecha    = rawFecha != null ? DateTime.tryParse(rawFecha.toString()) : null;
    final fmt      = DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'es');

    return DraggableScrollableSheet(
      initialChildSize: 0.6, maxChildSize: 0.9, minChildSize: 0.35,
      expand: false,
      builder: (_, scroll) => Column(children: [
        Container(width: 40, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: AppTheme.dividerGray,
                borderRadius: BorderRadius.circular(2))),
        Expanded(
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              // Tipo badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppTheme.alertOrange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6)),
                child: Text(_tipoLabel(evento['tipo']?.toString() ?? ''),
                    style: const TextStyle(color: AppTheme.alertOrange,
                        fontWeight: FontWeight.w700, fontSize: 12)),
              ),
              const SizedBox(height: 10),
              Text(evento['titulo']?.toString() ?? '',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                      color: AppTheme.primaryBlueDark)),
              const SizedBox(height: 8),
              if ((evento['descripcion']?.toString() ?? '').isNotEmpty) ...[
                const Divider(),
                Text(evento['descripcion'].toString(),
                    style: const TextStyle(fontSize: 14, color: AppTheme.textMid, height: 1.6)),
                const SizedBox(height: 12),
              ],
              if (fecha != null)
                _DetalleRow(icon: Icons.calendar_today,
                    label: 'Fecha', valor: fmt.format(fecha)),
              if ((evento['hora_inicio']?.toString() ?? '').isNotEmpty)
                _DetalleRow(icon: Icons.access_time_outlined,
                    label: 'Hora inicio', valor: evento['hora_inicio'].toString()),
              if ((evento['hora_fin']?.toString() ?? '').isNotEmpty)
                _DetalleRow(icon: Icons.access_time_filled_outlined,
                    label: 'Hora fin', valor: evento['hora_fin'].toString()),
              if ((evento['lugar']?.toString() ?? '').isNotEmpty)
                _DetalleRow(icon: Icons.location_on_outlined,
                    label: 'Lugar', valor: evento['lugar'].toString()),
              _DetalleRow(icon: Icons.school_outlined,
                  label: 'Curso',
                  valor: (evento['es_global'] == 1 || evento['es_global'] == true)
                      ? 'Toda la institución'
                      : (evento['curso'] ?? evento['nombre_curso'] ?? '—').toString()),
              if ((evento['creador_nombre']?.toString() ?? '').isNotEmpty)
                _DetalleRow(icon: Icons.person_outlined,
                    label: 'Creado por',
                    valor: '${evento['creador_nombre']} ${evento['creador_apellido'] ?? ''}'),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar')),
            ],
          ),
        ),
      ]),
    );
  }

  String _tipoLabel(String tipo) => switch (tipo) {
    'evaluacion'    => 'Evaluación',
    'examen'        => 'Examen',
    'evento'        => 'Evento',
    'excursion'     => 'Excursión',
    'izacion'       => 'Ización',
    'reunion_padres'=> 'Reunión de padres',
    _               => 'Otro',
  };
}

class _DetalleRow extends StatelessWidget {
  final IconData icon; final String label, valor;
  const _DetalleRow({required this.icon, required this.label, required this.valor});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Icon(icon, size: 16, color: AppTheme.primaryBlue),
      const SizedBox(width: 10),
      Text('$label: ', style: const TextStyle(fontSize: 13, color: AppTheme.textMid)),
      Expanded(child: Text(valor, style: const TextStyle(fontSize: 13,
          fontWeight: FontWeight.w600, color: AppTheme.textDark))),
    ]),
  );
}

// ── Bottom sheet crear evento ─────────────────────────────
class _CrearEventoSheet extends StatefulWidget {
  final VoidCallback onCreado;
  const _CrearEventoSheet({required this.onCreado});
  @override
  State<_CrearEventoSheet> createState() => _CrearEventoSheetState();
}

class _CrearEventoSheetState extends State<_CrearEventoSheet> {
  final _tituloCtrl = TextEditingController();
  final _descCtrl   = TextEditingController();
  final _lugarCtrl  = TextEditingController();

  String    _tipo      = 'evento';
  bool      _esGlobal  = true;
  int?      _idCurso;
  DateTime? _fecha;
  TimeOfDay? _horaInicio;
  TimeOfDay? _horaFin;
  bool      _saving    = false;
  String?   _error;

  List<Map<String, dynamic>> _cursos = [];
  bool _loadingCursos = true;

  static const _tipos = [
    ('evento',         'Evento'),
    ('evaluacion',     'Evaluación'),
    ('examen',         'Examen'),
    ('excursion',      'Excursión'),
    ('izacion',        'Ización'),
    ('reunion_padres', 'Reunión padres'),
    ('otro',           'Otro'),
  ];

  @override
  void initState() { super.initState(); _loadCursos(); }

  @override
  void dispose() {
    _tituloCtrl.dispose(); _descCtrl.dispose(); _lugarCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCursos() async {
    try {
      final res  = await ApiService().get(AppConstants.cursos,
          queryParams: {'limit': '100', 'page': '1'});
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      setState(() { _cursos = list.cast<Map<String, dynamic>>(); _loadingCursos = false; });
    } catch (_) { setState(() => _loadingCursos = false); }
  }

  Future<void> _pickFecha() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _fecha = d);
  }

  Future<void> _pickHora(bool esInicio) async {
    final t = await showTimePicker(
        context: context,
        initialTime: esInicio
            ? (_horaInicio ?? const TimeOfDay(hour: 8, minute: 0))
            : (_horaFin ?? const TimeOfDay(hour: 9, minute: 0)));
    if (t != null) setState(() => esInicio ? _horaInicio = t : _horaFin = t);
  }

  String _fmtHora(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}:00';

  Future<void> _guardar() async {
    if (_tituloCtrl.text.trim().isEmpty) {
      setState(() => _error = 'El título es obligatorio');
      return;
    }
    if (_fecha == null) {
      setState(() => _error = 'Selecciona una fecha');
      return;
    }
    if (!_esGlobal && _idCurso == null) {
      setState(() => _error = 'Selecciona un curso o marca como global');
      return;
    }

    setState(() { _saving = true; _error = null; });
    try {
      await ApiService().post(AppConstants.actividades, {
        'titulo':      _tituloCtrl.text.trim(),
        'descripcion': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        'tipo':        _tipo,
        'fecha':       '${_fecha!.year}-'
                       '${_fecha!.month.toString().padLeft(2,'0')}-'
                       '${_fecha!.day.toString().padLeft(2,'0')}',
        if (_horaInicio != null) 'hora_inicio': _fmtHora(_horaInicio!),
        if (_horaFin    != null) 'hora_fin':    _fmtHora(_horaFin!),
        if (_lugarCtrl.text.trim().isNotEmpty) 'lugar': _lugarCtrl.text.trim(),
        if (!_esGlobal && _idCurso != null) 'id_curso': _idCurso,
        'es_global': _esGlobal,
      });
      widget.onCreado();
      if (mounted) Navigator.pop(context);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Evento creado exitosamente'),
        backgroundColor: AppTheme.successGreen,
      ));
    } catch (e) {
      setState(() { _saving = false; _error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.8, maxChildSize: 0.95, minChildSize: 0.5,
        expand: false,
        builder: (_, scroll) => Column(children: [
          Container(width: 40, height: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: AppTheme.dividerGray,
                  borderRadius: BorderRadius.circular(2))),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              Icon(Icons.event_note, color: AppTheme.alertOrange),
              SizedBox(width: 8),
              Text('Programar evento', style: TextStyle(fontWeight: FontWeight.w700,
                  fontSize: 16, color: AppTheme.primaryBlue)),
            ])),
          const Divider(height: 12),
          Expanded(
            child: ListView(controller: scroll, padding: const EdgeInsets.all(16),
              children: [
                // Título
                TextFormField(
                  controller: _tituloCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Título *',
                      prefixIcon: Icon(Icons.title)),
                ),
                const SizedBox(height: 12),

                // Tipo
                DropdownButtonFormField<String>(
                  value: _tipo,
                  decoration: const InputDecoration(
                      labelText: 'Tipo de evento *',
                      prefixIcon: Icon(Icons.category_outlined)),
                  items: _tipos.map((t) => DropdownMenuItem(
                    value: t.$1, child: Text(t.$2))).toList(),
                  onChanged: (v) => setState(() => _tipo = v!),
                ),
                const SizedBox(height: 12),

                // Descripción
                TextFormField(
                  controller: _descCtrl, maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Descripción (opcional)',
                      prefixIcon: Icon(Icons.article_outlined),
                      alignLabelWithHint: true),
                ),
                const SizedBox(height: 12),

                // Lugar
                TextFormField(
                  controller: _lugarCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Lugar (opcional)',
                      prefixIcon: Icon(Icons.location_on_outlined)),
                ),
                const SizedBox(height: 12),

                // Fecha
                InkWell(
                  onTap: _pickFecha,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                        labelText: 'Fecha *',
                        prefixIcon: Icon(Icons.calendar_today)),
                    child: Text(
                      _fecha == null ? 'Seleccionar fecha'
                          : DateFormat('d MMM yyyy', 'es').format(_fecha!),
                      style: TextStyle(color: _fecha == null
                          ? AppTheme.textLight : AppTheme.textDark),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Horas
                Row(children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickHora(true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                            labelText: 'Hora inicio',
                            prefixIcon: Icon(Icons.access_time_outlined,
                                size: 18)),
                        child: Text(
                          _horaInicio == null ? '--:--' : _fmtHora(_horaInicio!).substring(0,5),
                          style: TextStyle(color: _horaInicio == null
                              ? AppTheme.textLight : AppTheme.textDark),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickHora(false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                            labelText: 'Hora fin',
                            prefixIcon: Icon(Icons.access_time_filled_outlined,
                                size: 18)),
                        child: Text(
                          _horaFin == null ? '--:--' : _fmtHora(_horaFin!).substring(0,5),
                          style: TextStyle(color: _horaFin == null
                              ? AppTheme.textLight : AppTheme.textDark),
                        ),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),

                // Switch global
                SwitchListTile(
                  title: const Text('Evento institucional (todos)'),
                  subtitle: const Text('Aplica para toda la comunidad'),
                  value: _esGlobal,
                  activeColor: AppTheme.primaryBlue,
                  onChanged: (v) => setState(() { _esGlobal = v; if (v) _idCurso = null; }),
                  contentPadding: EdgeInsets.zero,
                ),

                // Curso
                if (!_esGlobal) ...[
                  const SizedBox(height: 4),
                  _loadingCursos
                      ? const Center(child: CircularProgressIndicator())
                      : DropdownButtonFormField<int>(
                          value: _idCurso,
                          decoration: const InputDecoration(
                              labelText: 'Curso *',
                              prefixIcon: Icon(Icons.school_outlined)),
                          hint: const Text('Selecciona un curso'),
                          items: _cursos.map((c) => DropdownMenuItem(
                            value: c['id_curso'] as int?,
                            child: Text(c['nombre'] as String? ?? ''),
                          )).toList(),
                          onChanged: (v) => setState(() => _idCurso = v),
                        ),
                ],

                // Error
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.alertRed.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.alertRed.withOpacity(0.3)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.error_outline,
                          color: AppTheme.alertRed, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!,
                          style: const TextStyle(color: AppTheme.alertRed, fontSize: 12))),
                    ]),
                  ),
                ],

                const SizedBox(height: 20),
                SizedBox(height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _guardar,
                    icon: _saving
                        ? const SizedBox(width: 18, height: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.save_outlined),
                    label: const Text('Guardar evento'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.alertOrange),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}