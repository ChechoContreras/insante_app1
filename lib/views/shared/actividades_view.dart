// lib/views/shared/actividades_view.dart
// Vista de actividades — todos los roles pueden ver
// Docente y Admin pueden crear, editar y eliminar
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/actividad_controller.dart';
import '../../models/actividad_model.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class ActividadesView extends StatefulWidget {
  const ActividadesView({super.key});
  @override
  State<ActividadesView> createState() => _ActividadesViewState();
}

class _ActividadesViewState extends State<ActividadesView> {
  String? _filtroTipo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<ActividadController>().fetchActividades(reset: true));
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<ActividadController>();
    final rol  = context.watch<AuthController>().currentUser?.rol ?? '';
    final puedeEditar = rol == 'docente' || rol == 'administrador';

    var lista = ctrl.actividades;
    if (_filtroTipo != null) {
      lista = lista.where((a) => a.tipo == _filtroTipo).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Actividades'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ctrl.fetchActividades(reset: true),
          ),
        ],
      ),
      floatingActionButton: puedeEditar
          ? FloatingActionButton.extended(
              onPressed: () => _CrearActividadSheet.mostrar(context),
              icon: const Icon(Icons.add),
              label: const Text('Nueva actividad'),
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
            )
          : null,
      body: Column(children: [
        // Filtros por tipo
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              _TipoChip(label: 'Todas', sel: _filtroTipo == null,
                  onTap: () => setState(() => _filtroTipo = null)),
              const SizedBox(width: 6),
              ..._tipos.map((t) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: _TipoChip(
                  label: _tipoLabel(t),
                  sel: _filtroTipo == t,
                  color: _tipoColor(t),
                  onTap: () => setState(() => _filtroTipo = t),
                ),
              )),
            ]),
          ),
        ),
        const Divider(height: 1),

        Expanded(
          child: ctrl.loading && lista.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : lista.isEmpty
                  ? EmptyState(
                      icon: Icons.event_outlined,
                      message: _filtroTipo != null
                          ? 'Sin actividades de este tipo'
                          : 'Sin actividades registradas')
                  : RefreshIndicator(
                      onRefresh: () => ctrl.fetchActividades(reset: true),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: lista.length,
                        itemBuilder: (ctx, i) => _ActividadCard(
                          actividad:    lista[i],
                          puedeEditar:  puedeEditar,
                          onTap: () => _DetalleActividadSheet.mostrar(
                              context, lista[i], puedeEditar),
                        ),
                      ),
                    ),
        ),
      ]),
    );
  }

  static const _tipos = [
    'evaluacion', 'examen', 'evento', 'excursion',
    'izacion', 'reunion_padres', 'otro',
  ];

  static String _tipoLabel(String t) => switch (t) {
    'evaluacion'     => 'Evaluación',
    'examen'         => 'Examen',
    'evento'         => 'Evento',
    'excursion'      => 'Excursión',
    'izacion'        => 'Ización',
    'reunion_padres' => 'Reunión',
    'otro'           => 'Otro',
    _                => t,
  };

  static Color _tipoColor(String t) => switch (t) {
    'evaluacion'     => AppTheme.prioAlta,
    'examen'         => AppTheme.alertRed,
    'evento'         => AppTheme.primaryBlue,
    'excursion'      => AppTheme.successGreen,
    'izacion'        => AppTheme.primaryBlueMid,
    'reunion_padres' => AppTheme.alertOrange,
    'otro'           => AppTheme.textLight,
    _                => AppTheme.textMid,
  };
}

// ── Tarjeta de actividad ──────────────────────────────────
class _ActividadCard extends StatelessWidget {
  final ActividadModel actividad;
  final bool puedeEditar;
  final VoidCallback onTap;
  const _ActividadCard({required this.actividad, required this.puedeEditar,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fmt   = DateFormat('d MMM yyyy', 'es');
    final color = _tipoColor(actividad.tipo);
    final hoy   = DateTime.now();
    final esPasada = actividad.fecha.isBefore(
        DateTime(hoy.year, hoy.month, hoy.day));

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            // Ícono tipo
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(_tipoIcon(actividad.tipo), color: color, size: 22),
            ),
            const SizedBox(width: 12),

            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(actividad.tipoLabel, style: TextStyle(
                        fontSize: 10, color: color, fontWeight: FontWeight.w700)),
                  ),
                  if (actividad.esGlobal) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('Institucional', style: TextStyle(
                          fontSize: 10, color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w600)),
                    ),
                  ],
                ]),
                const SizedBox(height: 4),
                Text(actividad.titulo, style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(children: [
                  Icon(Icons.calendar_today, size: 12,
                      color: esPasada ? AppTheme.textLight : color),
                  const SizedBox(width: 4),
                  Text(fmt.format(actividad.fecha), style: TextStyle(
                      fontSize: 11,
                      color: esPasada ? AppTheme.textLight : color,
                      fontWeight: FontWeight.w500)),
                  if (actividad.horaInicio != null) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.access_time, size: 12, color: AppTheme.textLight),
                    const SizedBox(width: 2),
                    Text(actividad.horaInicio!, style: const TextStyle(
                        fontSize: 11, color: AppTheme.textLight)),
                  ],
                ]),
                if (actividad.curso != null)
                  Text(actividad.curso!, style: const TextStyle(
                      fontSize: 11, color: AppTheme.textMid)),
              ],
            )),

            Icon(Icons.chevron_right, color: AppTheme.textLight),
          ]),
        ),
      ),
    );
  }

  static Color _tipoColor(String t) => switch (t) {
    'evaluacion'     => AppTheme.prioAlta,
    'examen'         => AppTheme.alertRed,
    'evento'         => AppTheme.primaryBlue,
    'excursion'      => AppTheme.successGreen,
    'izacion'        => AppTheme.primaryBlueMid,
    'reunion_padres' => AppTheme.alertOrange,
    _                => AppTheme.textLight,
  };

  static IconData _tipoIcon(String t) => switch (t) {
    'evaluacion'     => Icons.quiz_outlined,
    'examen'         => Icons.assignment_outlined,
    'evento'         => Icons.event_outlined,
    'excursion'      => Icons.directions_bus_outlined,
    'izacion'        => Icons.flag_outlined,
    'reunion_padres' => Icons.groups_outlined,
    _                => Icons.circle_outlined,
  };
}

// ── Detalle de actividad ──────────────────────────────────
class _DetalleActividadSheet extends StatelessWidget {
  final ActividadModel actividad;
  final bool puedeEditar;
  const _DetalleActividadSheet({required this.actividad, required this.puedeEditar});

  static void mostrar(BuildContext ctx, ActividadModel a, bool puedeEditar) {
    showModalBottomSheet(
      context: ctx, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _DetalleActividadSheet(actividad: a, puedeEditar: puedeEditar),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt   = DateFormat('d MMMM yyyy', 'es');
    final color = _ActividadCard._tipoColor(actividad.tipo);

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
            // Tipo + institucional
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color,
                    borderRadius: BorderRadius.circular(6)),
                child: Text(actividad.tipoLabel, style: const TextStyle(
                    color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              if (actividad.esGlobal) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
                  ),
                  child: const Text('Institucional', style: TextStyle(
                      color: AppTheme.primaryBlue, fontSize: 11,
                      fontWeight: FontWeight.w600)),
                ),
              ],
            ]),
            const SizedBox(height: 10),

            Text(actividad.titulo, style: const TextStyle(fontSize: 18,
                fontWeight: FontWeight.w800, color: AppTheme.primaryBlueDark)),

            if ((actividad.descripcion ?? '').isNotEmpty) ...[
              const Divider(height: 20),
              Text(actividad.descripcion!, style: const TextStyle(
                  fontSize: 14, color: AppTheme.textMid, height: 1.6)),
            ],
            const SizedBox(height: 12),

            _Row(icon: Icons.calendar_today, label: 'Fecha',
                valor: fmt.format(actividad.fecha)),
            if (actividad.horaInicio != null)
              _Row(icon: Icons.access_time, label: 'Hora inicio',
                  valor: actividad.horaInicio!),
            if (actividad.horaFin != null)
              _Row(icon: Icons.access_time_filled, label: 'Hora fin',
                  valor: actividad.horaFin!),
            if (actividad.lugar != null)
              _Row(icon: Icons.location_on_outlined, label: 'Lugar',
                  valor: actividad.lugar!),
            if (actividad.curso != null)
              _Row(icon: Icons.school_outlined, label: 'Curso',
                  valor: actividad.curso!),
            if (actividad.creadorNombre != null)
              _Row(icon: Icons.person_outlined, label: 'Creado por',
                  valor: actividad.creadorNombre!),

            if (puedeEditar) ...[
              const Divider(height: 24),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _CrearActividadSheet.mostrar(context,
                          actividadExistente: actividad);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryBlue),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Eliminar actividad'),
                          content: Text(
                              '¿Eliminar "${actividad.titulo}"? Esta acción no se puede deshacer.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancelar')),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.alertRed,
                                  foregroundColor: Colors.white),
                              child: const Text('Eliminar'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        final ok = await context.read<ActividadController>()
                            .eliminar(actividad.idActividad);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(ok ? 'Actividad eliminada' : 'Error al eliminar'),
                            backgroundColor: ok ? AppTheme.successGreen : AppTheme.alertRed,
                          ));
                        }
                      }
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Eliminar'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.alertRed,
                        side: const BorderSide(color: AppTheme.alertRed)),
                  ),
                ),
              ]),
            ],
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
  final IconData icon; final String label, valor;
  const _Row({required this.icon, required this.label, required this.valor});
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

// ── Crear / Editar actividad ──────────────────────────────
class _CrearActividadSheet extends StatefulWidget {
  final ActividadModel? actividadExistente;
  const _CrearActividadSheet({this.actividadExistente});

  static void mostrar(BuildContext context, {ActividadModel? actividadExistente}) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _CrearActividadSheet(actividadExistente: actividadExistente),
    );
  }

  @override
  State<_CrearActividadSheet> createState() => _CrearActividadSheetState();
}

class _CrearActividadSheetState extends State<_CrearActividadSheet> {
  final _tituloCtrl = TextEditingController();
  final _descCtrl   = TextEditingController();
  final _lugarCtrl  = TextEditingController();

  String    _tipo      = 'evento';
  DateTime? _fecha;
  TimeOfDay? _horaInicio;
  TimeOfDay? _horaFin;
  bool      _esGlobal  = false;
  int?      _idCurso;
  List<Map<String, dynamic>> _cursos = [];
  bool    _loadingCursos = true;

  bool get _editando => widget.actividadExistente != null;

  static const _tipos = [
    'evaluacion', 'examen', 'evento', 'excursion',
    'izacion', 'reunion_padres', 'otro',
  ];

  @override
  void initState() {
    super.initState();
    final a = widget.actividadExistente;
    if (a != null) {
      _tituloCtrl.text = a.titulo;
      _descCtrl.text   = a.descripcion ?? '';
      _lugarCtrl.text  = a.lugar ?? '';
      _tipo      = a.tipo;
      _fecha     = a.fecha;
      _esGlobal  = a.esGlobal;
      _idCurso   = a.idCurso;
    }
    _cargarCursos();
  }

  @override
  void dispose() {
    _tituloCtrl.dispose(); _descCtrl.dispose(); _lugarCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarCursos() async {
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
      initialDate: _fecha ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (d != null) setState(() => _fecha = d);
  }

  Future<void> _pickHora(bool inicio) async {
    final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now());
    if (t != null) setState(() {
      if (inicio) _horaInicio = t; else _horaFin = t;
    });
  }

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _guardar() async {
    if (_tituloCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('El título es requerido'), backgroundColor: AppTheme.alertRed));
      return;
    }
    if (_fecha == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Selecciona una fecha'), backgroundColor: AppTheme.alertRed));
      return;
    }

    final ctrl  = context.read<ActividadController>();
    final fecha = '${_fecha!.year}-${_fecha!.month.toString().padLeft(2,'0')}-${_fecha!.day.toString().padLeft(2,'0')}';
    bool ok;

    if (_editando) {
      ok = await ctrl.actualizar(
        widget.actividadExistente!.idActividad,
        titulo:      _tituloCtrl.text.trim(),
        descripcion: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        tipo:        _tipo,
        fecha:       fecha,
        horaInicio:  _horaInicio != null ? _fmtTime(_horaInicio!) : null,
        horaFin:     _horaFin    != null ? _fmtTime(_horaFin!)    : null,
        lugar:       _lugarCtrl.text.trim().isEmpty ? null : _lugarCtrl.text.trim(),
        esGlobal:    _esGlobal,
      );
    } else {
      ok = await ctrl.crear(
        titulo:      _tituloCtrl.text.trim(),
        descripcion: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        tipo:        _tipo,
        fecha:       fecha,
        horaInicio:  _horaInicio != null ? _fmtTime(_horaInicio!) : null,
        horaFin:     _horaFin    != null ? _fmtTime(_horaFin!)    : null,
        lugar:       _lugarCtrl.text.trim().isEmpty ? null : _lugarCtrl.text.trim(),
        idCurso:     _esGlobal ? null : _idCurso,
        esGlobal:    _esGlobal,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? (_editando ? 'Actividad actualizada' : 'Actividad creada')
          : (ctrl.error ?? 'Error')),
      backgroundColor: ok ? AppTheme.successGreen : AppTheme.alertRed,
    ));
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              Icon(_editando ? Icons.edit_outlined : Icons.add_circle_outline,
                  color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(_editando ? 'Editar actividad' : 'Nueva actividad',
                  style: const TextStyle(fontWeight: FontWeight.w700,
                      fontSize: 16, color: AppTheme.primaryBlue)),
            ]),
          ),
          const Divider(height: 8),
          Expanded(child: ListView(controller: scroll,
            padding: const EdgeInsets.all(16),
            children: [
              // Título
              TextFormField(controller: _tituloCtrl,
                decoration: const InputDecoration(labelText: 'Título *',
                    prefixIcon: Icon(Icons.title))),
              const SizedBox(height: 12),

              // Tipo
              DropdownButtonFormField<String>(
                value: _tipo,
                decoration: const InputDecoration(labelText: 'Tipo *',
                    prefixIcon: Icon(Icons.category_outlined)),
                items: _tipos.map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(_tipoLabel(t)),
                )).toList(),
                onChanged: (v) => setState(() => _tipo = v!),
              ),
              const SizedBox(height: 12),

              // Fecha
              InkWell(onTap: _pickFecha,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Fecha *',
                      prefixIcon: Icon(Icons.calendar_today)),
                  child: Text(_fecha == null ? 'Seleccionar fecha'
                      : DateFormat('d MMM yyyy', 'es').format(_fecha!),
                      style: TextStyle(color: _fecha == null
                          ? AppTheme.textLight : AppTheme.textDark)),
                ),
              ),
              const SizedBox(height: 12),

              // Horas
              Row(children: [
                Expanded(child: InkWell(onTap: () => _pickHora(true),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Hora inicio',
                        prefixIcon: Icon(Icons.access_time)),
                    child: Text(_horaInicio == null ? 'Opcional'
                        : _fmtTime(_horaInicio!),
                        style: TextStyle(color: _horaInicio == null
                            ? AppTheme.textLight : AppTheme.textDark)),
                  ),
                )),
                const SizedBox(width: 10),
                Expanded(child: InkWell(onTap: () => _pickHora(false),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Hora fin',
                        prefixIcon: Icon(Icons.access_time_filled)),
                    child: Text(_horaFin == null ? 'Opcional'
                        : _fmtTime(_horaFin!),
                        style: TextStyle(color: _horaFin == null
                            ? AppTheme.textLight : AppTheme.textDark)),
                  ),
                )),
              ]),
              const SizedBox(height: 12),

              // Lugar
              TextFormField(controller: _lugarCtrl,
                decoration: const InputDecoration(labelText: 'Lugar (opcional)',
                    prefixIcon: Icon(Icons.location_on_outlined))),
              const SizedBox(height: 12),

              // Global
              SwitchListTile(
                title: const Text('Evento institucional (todos los cursos)'),
                value: _esGlobal, activeColor: AppTheme.primaryBlue,
                onChanged: (v) => setState(() {
                  _esGlobal = v; if (v) _idCurso = null; }),
                contentPadding: EdgeInsets.zero,
              ),

              // Curso
              if (!_esGlobal) ...[
                _loadingCursos
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<int>(
                        value: _idCurso,
                        decoration: const InputDecoration(
                            labelText: 'Curso (opcional)',
                            prefixIcon: Icon(Icons.school_outlined)),
                        hint: const Text('Seleccionar curso'),
                        items: _cursos.map((c) => DropdownMenuItem(
                          value: c['id_curso'] as int?,
                          child: Text(c['nombre'] as String? ?? ''),
                        )).toList(),
                        onChanged: (v) => setState(() => _idCurso = v),
                      ),
                const SizedBox(height: 12),
              ],

              // Descripción
              TextFormField(controller: _descCtrl, maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descripción (opcional)',
                    prefixIcon: Icon(Icons.article_outlined),
                    alignLabelWithHint: true)),
              const SizedBox(height: 20),

              SizedBox(height: 48,
                child: ElevatedButton.icon(
                  onPressed: _guardar,
                  icon: Icon(_editando ? Icons.save : Icons.send),
                  label: Text(_editando ? 'Guardar cambios' : 'Crear actividad'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          )),
        ]),
      ),
    );
  }

  static String _tipoLabel(String t) => switch (t) {
    'evaluacion'     => 'Evaluación',
    'examen'         => 'Examen',
    'evento'         => 'Evento',
    'excursion'      => 'Excursión',
    'izacion'        => 'Ización',
    'reunion_padres' => 'Reunión de padres',
    'otro'           => 'Otro',
    _                => t,
  };
}

// ── Chip de filtro ────────────────────────────────────────
class _TipoChip extends StatelessWidget {
  final String label; final bool sel; final Color? color; final VoidCallback onTap;
  const _TipoChip({required this.label, required this.sel,
      required this.onTap, this.color});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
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
