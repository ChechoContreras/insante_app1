// lib/views/admin/home_admin.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/aviso_controller.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';
import '../shared/actividades_view.dart';
import 'publicar_aviso_admin.dart';

class HomeAdmin extends StatefulWidget {
  const HomeAdmin({super.key});
  @override
  State<HomeAdmin> createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<AvisoController>().fetchAvisos());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Administrativo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(AppRouteNames.notificaciones),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => context.push(AppRouteNames.perfil),
              child: const CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.accentYellow,
                child: Icon(Icons.admin_panel_settings,
                    color: AppTheme.primaryBlueDark, size: 18),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [
          _TabDashboard(),
          _TabAvisosAdmin(),
          _TabEventosAdmin(),
          _TabPerfilAdmin(),
        ],
      ),
      floatingActionButton: _tab == 1
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PublicarAvisoAdminView())),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo aviso'),
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.campaign_outlined),
              activeIcon: Icon(Icons.campaign), label: 'Avisos'),
          BottomNavigationBarItem(
              icon: Icon(Icons.event_outlined),
              activeIcon: Icon(Icons.event), label: 'Eventos'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

// ── Tab Dashboard ─────────────────────────────────────────
class _TabDashboard extends StatelessWidget {
  const _TabDashboard();
  @override
  Widget build(BuildContext context) {
    final avisos = context.watch<AvisoController>().avisos;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppTheme.primaryBlueDark, AppTheme.primaryBlueMid]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            Container(width: 52, height: 52,
                decoration: const BoxDecoration(
                    color: AppTheme.accentYellow, shape: BoxShape.circle),
                child: const Icon(Icons.school,
                    color: AppTheme.primaryBlueDark, size: 28)),
            const SizedBox(width: 14),
            const Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Instituto Santa Teresita',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.w700, fontSize: 15)),
                Text('Panel de Rectoría / Administración',
                    style: TextStyle(color: AppTheme.accentYellow, fontSize: 11)),
              ],
            )),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('Estadísticas del sistema',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15,
                color: AppTheme.primaryBlue)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.4,
          children: [
            _AdminStat(icon: Icons.campaign, label: 'Avisos publicados',
                valor: '${avisos.length}', color: AppTheme.primaryBlue),
            _AdminStat(icon: Icons.priority_high, label: 'Urgentes activos',
                valor: '${avisos.where((a) => a.prioridad == 'alta').length}',
                color: AppTheme.prioAlta),
            _AdminStat(icon: Icons.verified_user, label: 'Institucionales',
                valor: '${avisos.where((a) => a.esGlobal).length}',
                color: AppTheme.alertOrange),
            _AdminStat(icon: Icons.how_to_reg, label: 'Con confirmación',
                valor: '${avisos.where((a) => a.requiereConfirmacion).length}',
                color: AppTheme.successGreen),
          ],
        ),
        const SizedBox(height: 20),
        const Text('Acciones rápidas',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15,
                color: AppTheme.primaryBlue)),
        const SizedBox(height: 10),
        _AdminAction(
          icon: Icons.campaign, label: 'Publicar comunicado institucional',
          subtitle: 'Visible para toda la comunidad', color: AppTheme.primaryBlue,
          onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const PublicarAvisoAdminView())),
        ),
        _AdminAction(
          icon: Icons.event_note, label: 'Programar evento institucional',
          subtitle: 'Calendario escolar', color: AppTheme.alertOrange,
          onTap: () => context.push(AppRouteNames.eventos),
        ),
        _AdminAction(
          icon: Icons.people, label: 'Gestionar usuarios',
          subtitle: 'Roles, matrícula y vinculaciones', color: AppTheme.successGreen,
          onTap: () => _abrirSheet(context, const _GestionUsuariosSheet()),
        ),
        _AdminAction(
          icon: Icons.school, label: 'Asignar docente a curso',
          subtitle: 'Vincular profesor con materia y grupo',
          color: AppTheme.primaryBlueMid,
          onTap: () => _abrirSheet(context, const _AsignarDocenteSheet()),
        ),
        _AdminAction(
          icon: Icons.how_to_reg, label: 'Matricular estudiante',
          subtitle: 'Vincular estudiante con un curso',
          color: AppTheme.successGreen,
          onTap: () => _abrirSheet(context, const _MatricularEstudianteSheet()),
        ),
        _AdminAction(
          icon: Icons.event_outlined, label: 'Ver actividades',
          subtitle: 'Evaluaciones, eventos y excursiones',
          color: AppTheme.primaryBlue,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ActividadesView())),
        ),
      ],
    );
  }

  void _abrirSheet(BuildContext context, Widget sheet) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => sheet,
    );
  }
}

// ── Sheet: Gestión de usuarios ────────────────────────────
class _GestionUsuariosSheet extends StatefulWidget {
  const _GestionUsuariosSheet();
  @override
  State<_GestionUsuariosSheet> createState() => _GestionUsuariosSheetState();
}

class _GestionUsuariosSheetState extends State<_GestionUsuariosSheet> {
  List<Map<String, dynamic>> _usuarios = [];
  bool   _loading   = true;
  String _filtroRol = 'todos';
  static const _roles = ['todos','acudiente','docente','estudiante','administrador'];

  @override
  void initState() { super.initState(); _cargar(); }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final q = <String, String>{'page': '1', 'limit': '100'};
      if (_filtroRol != 'todos') q['rol'] = _filtroRol;
      final res  = await ApiService().get('/usuarios', queryParams: q);
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      setState(() { _usuarios = list.cast<Map<String, dynamic>>(); _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75, maxChildSize: 0.95, minChildSize: 0.4,
      expand: false,
      builder: (_, scroll) => Column(children: [
        Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: AppTheme.dividerGray,
                borderRadius: BorderRadius.circular(2))),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Icon(Icons.people, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('Gestión de usuarios', style: TextStyle(
                fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.primaryBlue)),
          ])),
        const SizedBox(height: 8),
        SizedBox(height: 36,
          child: ListView(scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: _roles.map((r) {
              final sel = _filtroRol == r;
              return Padding(padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () { setState(() => _filtroRol = r); _cargar(); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel ? AppTheme.primaryBlue : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.primaryBlue),
                    ),
                    child: Text(r == 'todos' ? 'Todos' : r,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : AppTheme.primaryBlue)),
                  ),
                ));
            }).toList(),
          ),
        ),
        const Divider(height: 12),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _usuarios.isEmpty
                  ? const Center(child: Text('Sin usuarios'))
                  : ListView.builder(
                      controller: scroll, itemCount: _usuarios.length,
                      itemBuilder: (_, i) {
                        final u   = _usuarios[i];
                        final rol = u['rol'] as String? ?? '';
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _rolColor(rol).withOpacity(0.15),
                            child: Text(
                              (u['nombre'] as String? ?? '?').isNotEmpty
                                  ? (u['nombre'] as String)[0].toUpperCase() : '?',
                              style: TextStyle(color: _rolColor(rol),
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                          title: Text('${u['nombre'] ?? ''} ${u['apellido'] ?? ''}',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          subtitle: Text(u['email'] as String? ?? '',
                              style: const TextStyle(fontSize: 11)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _rolColor(rol).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(rol, style: TextStyle(fontSize: 10,
                                color: _rolColor(rol), fontWeight: FontWeight.w600)),
                          ),
                        );
                      },
                    ),
        ),
      ]),
    );
  }

  Color _rolColor(String rol) => switch (rol) {
    'administrador' => AppTheme.prioAlta,
    'docente'       => AppTheme.primaryBlue,
    'acudiente'     => AppTheme.successGreen,
    'estudiante'    => AppTheme.alertOrange,
    _               => AppTheme.textMid,
  };
}

// ── Sheet: Asignar docente a curso ────────────────────────
class _AsignarDocenteSheet extends StatefulWidget {
  const _AsignarDocenteSheet();
  @override
  State<_AsignarDocenteSheet> createState() => _AsignarDocenteSheetState();
}

class _AsignarDocenteSheetState extends State<_AsignarDocenteSheet> {
  final _materiaCtrl = TextEditingController();
  final _periodoCtrl = TextEditingController(text: '2026-1');
  List<Map<String, dynamic>> _cursos   = [];
  List<Map<String, dynamic>> _docentes = [];
  int?   _idCurso; int? _idDocente;
  bool   _loading = true; bool _saving = false;
  String? _error; String? _exito;

  @override
  void initState() { super.initState(); _cargar(); }
  @override
  void dispose() { _materiaCtrl.dispose(); _periodoCtrl.dispose(); super.dispose(); }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final rC = await ApiService().get(AppConstants.cursos, queryParams: {'limit':'100','page':'1'});
      final rD = await ApiService().get('/usuarios', queryParams: {'rol':'docente','limit':'100','page':'1'});
      // FIX: GET /cursos usa paginated con ...spread → resultado tiene 'rows' no 'data'
      final rawC = rC['data'];
      final rawD = rD['data'];
      setState(() {
        _cursos   = ((rawC is List ? rawC : []) as List).cast<Map<String, dynamic>>();
        _docentes = ((rawD is List ? rawD : []) as List).cast<Map<String, dynamic>>();
        _loading  = false;
      });
    } catch (e) { setState(() { _loading = false; _error = 'Error: $e'; }); }
  }

  Future<void> _asignar() async {
    if (_idCurso == null || _idDocente == null ||
        _materiaCtrl.text.trim().isEmpty || _periodoCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Completa todos los campos'); return;
    }
    setState(() { _saving = true; _error = null; _exito = null; });
    try {
      await ApiService().post('${AppConstants.cursos}/$_idCurso/asignar-docente', {
        'id_docente': _idDocente, 'materia': _materiaCtrl.text.trim(),
        'periodo': _periodoCtrl.text.trim(),
      });
      setState(() { _saving = false; _exito = 'Docente asignado correctamente'; });
      _materiaCtrl.clear(); _idCurso = null; _idDocente = null;
    } on ApiException catch (e) {
      setState(() { _saving = false; _error = e.message; });
    } catch (e) { setState(() { _saving = false; _error = 'Error: $e'; }); }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.65, maxChildSize: 0.9, minChildSize: 0.4, expand: false,
        builder: (_, scroll) => Column(children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: AppTheme.dividerGray,
                  borderRadius: BorderRadius.circular(2))),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              Icon(Icons.school, color: AppTheme.primaryBlueMid),
              SizedBox(width: 8),
              Text('Asignar docente a curso', style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.primaryBlue)),
            ])),
          const Divider(height: 12),
          Expanded(
            child: _loading ? const Center(child: CircularProgressIndicator())
                : ListView(controller: scroll, padding: const EdgeInsets.all(16), children: [
                    DropdownButtonFormField<int>(
                      value: _idCurso,
                      decoration: const InputDecoration(labelText: 'Curso *',
                          prefixIcon: Icon(Icons.class_outlined)),
                      hint: const Text('Selecciona un curso'),
                      items: _cursos.map((c) => DropdownMenuItem(
                        value: c['id_curso'] as int?,
                        child: Text(c['nombre'] as String? ?? ''))).toList(),
                      onChanged: (v) => setState(() => _idCurso = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: _idDocente,
                      decoration: const InputDecoration(labelText: 'Docente *',
                          prefixIcon: Icon(Icons.person_outlined)),
                      hint: const Text('Selecciona un docente'),
                      items: _docentes.map((d) => DropdownMenuItem(
                        value: d['id_usuario'] as int?,
                        child: Text('${d['nombre'] ?? ''} ${d['apellido'] ?? ''}'))).toList(),
                      onChanged: (v) => setState(() => _idDocente = v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(controller: _materiaCtrl,
                      decoration: const InputDecoration(labelText: 'Materia *',
                          prefixIcon: Icon(Icons.book_outlined), hintText: 'Ej: Matemáticas')),
                    const SizedBox(height: 12),
                    TextFormField(controller: _periodoCtrl,
                      decoration: const InputDecoration(labelText: 'Período *',
                          prefixIcon: Icon(Icons.calendar_month_outlined))),
                    const SizedBox(height: 16),
                    if (_error != null) _MsgBox(msg: _error!, isError: true),
                    if (_exito != null) _MsgBox(msg: _exito!, isError: false),
                    const SizedBox(height: 8),
                    SizedBox(height: 48, child: ElevatedButton.icon(
                      onPressed: _saving ? null : _asignar,
                      icon: _saving ? const SizedBox(width: 18, height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.check_rounded),
                      label: const Text('Asignar docente'),
                    )),
                  ]),
          ),
        ]),
      ),
    );
  }
}

// ── Sheet: Matricular estudiante ──────────────────────────
class _MatricularEstudianteSheet extends StatefulWidget {
  const _MatricularEstudianteSheet();
  @override
  State<_MatricularEstudianteSheet> createState() => _MatricularEstudianteSheetState();
}

class _MatricularEstudianteSheetState extends State<_MatricularEstudianteSheet> {
  final _periodoCtrl = TextEditingController(text: '2026-1');
  List<Map<String, dynamic>> _cursos      = [];
  List<Map<String, dynamic>> _estudiantes = [];
  int?   _idCurso; int? _idEstudiante;
  bool   _loading = true; bool _saving = false;
  String? _error; String? _exito;

  @override
  void initState() { super.initState(); _cargar(); }
  @override
  void dispose() { _periodoCtrl.dispose(); super.dispose(); }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final rC = await ApiService().get(AppConstants.cursos,
          queryParams: {'limit': '100', 'page': '1'});
      final rE = await ApiService().get('/usuarios',
          queryParams: {'rol': 'estudiante', 'limit': '100', 'page': '1'});
      final rawC = rC['data'];
      final rawE = rE['data'];
      setState(() {
        _cursos      = ((rawC is List ? rawC : []) as List).cast<Map<String, dynamic>>();
        _estudiantes = ((rawE is List ? rawE : []) as List).cast<Map<String, dynamic>>();
        _loading     = false;
      });
    } catch (e) { setState(() { _loading = false; _error = 'Error: $e'; }); }
  }

  Future<void> _matricular() async {
    if (_idCurso == null || _idEstudiante == null || _periodoCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Completa todos los campos'); return;
    }
    setState(() { _saving = true; _error = null; _exito = null; });
    try {
      // POST /cursos/:id/matricular → { id_estudiante, periodo }
      await ApiService().post(
        '${AppConstants.cursos}/$_idCurso/matricular',
        {
          'id_estudiante': _idEstudiante,
          'periodo':       _periodoCtrl.text.trim(),
        },
      );
      setState(() {
        _saving = false;
        _exito  = 'Estudiante matriculado correctamente';
        _idEstudiante = null;
      });
    } on ApiException catch (e) {
      setState(() { _saving = false; _error = e.message; });
    } catch (e) {
      setState(() { _saving = false; _error = 'Error: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.6, maxChildSize: 0.9, minChildSize: 0.4, expand: false,
        builder: (_, scroll) => Column(children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: AppTheme.dividerGray,
                  borderRadius: BorderRadius.circular(2))),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              Icon(Icons.how_to_reg, color: AppTheme.successGreen),
              SizedBox(width: 8),
              Text('Matricular estudiante', style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.primaryBlue)),
            ])),
          const Divider(height: 12),
          Expanded(
            child: _loading ? const Center(child: CircularProgressIndicator())
                : ListView(controller: scroll, padding: const EdgeInsets.all(16), children: [
                    // Curso
                    DropdownButtonFormField<int>(
                      value: _idCurso,
                      decoration: const InputDecoration(labelText: 'Curso *',
                          prefixIcon: Icon(Icons.class_outlined)),
                      hint: const Text('Selecciona un curso'),
                      items: _cursos.map((c) => DropdownMenuItem(
                        value: c['id_curso'] as int?,
                        child: Text(c['nombre'] as String? ?? ''))).toList(),
                      onChanged: (v) => setState(() => _idCurso = v),
                    ),
                    const SizedBox(height: 12),
                    // Estudiante
                    DropdownButtonFormField<int>(
                      value: _idEstudiante,
                      decoration: const InputDecoration(labelText: 'Estudiante *',
                          prefixIcon: Icon(Icons.person_outlined)),
                      hint: const Text('Selecciona un estudiante'),
                      items: _estudiantes.map((e) => DropdownMenuItem(
                        value: e['id_usuario'] as int?,
                        child: Text('${e['nombre'] ?? ''} ${e['apellido'] ?? ''}'))).toList(),
                      onChanged: (v) => setState(() => _idEstudiante = v),
                    ),
                    const SizedBox(height: 12),
                    // Período
                    TextFormField(
                      controller: _periodoCtrl,
                      decoration: const InputDecoration(labelText: 'Período *',
                          prefixIcon: Icon(Icons.calendar_month_outlined),
                          hintText: 'Ej: 2026-1'),
                    ),
                    const SizedBox(height: 16),
                    if (_error != null) _MsgBox(msg: _error!, isError: true),
                    if (_exito != null) _MsgBox(msg: _exito!, isError: false),
                    const SizedBox(height: 8),
                    SizedBox(height: 48, child: ElevatedButton.icon(
                      onPressed: _saving ? null : _matricular,
                      icon: _saving
                          ? const SizedBox(width: 18, height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.how_to_reg_rounded),
                      label: const Text('Matricular estudiante'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.successGreen),
                    )),
                  ]),
          ),
        ]),
      ),
    );
  }
}

// ── Tab Avisos Admin ──────────────────────────────────────
class _TabAvisosAdmin extends StatelessWidget {
  const _TabAvisosAdmin();
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AvisoController>();
    return RefreshIndicator(
      onRefresh: () => ctrl.fetchAvisos(),
      child: ctrl.loading && ctrl.avisos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ctrl.avisos.isEmpty
              ? const EmptyState(icon: Icons.campaign_outlined, message: 'Sin avisos publicados')
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: ctrl.avisos.length,
                  itemBuilder: (ctx, i) => AvisoCard(aviso: ctrl.avisos[i], onConfirmar: null),
                ),
    );
  }
}

// ── Tab Eventos Admin ─────────────────────────────────────
class _TabEventosAdmin extends StatefulWidget {
  const _TabEventosAdmin();
  @override
  State<_TabEventosAdmin> createState() => _TabEventosAdminState();
}

class _TabEventosAdminState extends State<_TabEventosAdmin> {
  List<Map<String, dynamic>> _actividades = [];
  bool _loading = true; String? _error;

  @override
  void initState() { super.initState(); _cargar(); }

  Future<void> _cargar() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res  = await ApiService().get(AppConstants.actividades,
          queryParams: {'page': '1', 'limit': '50'});
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      setState(() { _actividades = list.cast<Map<String, dynamic>>(); _loading = false; });
    } catch (e) { setState(() { _loading = false; _error = e.toString(); }); }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 48, color: AppTheme.textLight),
        const SizedBox(height: 12),
        Text(_error!, textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textMid)),
        const SizedBox(height: 16),
        ElevatedButton.icon(onPressed: _cargar,
            icon: const Icon(Icons.refresh), label: const Text('Reintentar')),
      ]));
    if (_actividades.isEmpty) return const EmptyState(
        icon: Icons.event_outlined, message: 'Sin eventos\nToca + en "Eventos" para crear uno');
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.builder(
        padding: const EdgeInsets.all(12), itemCount: _actividades.length,
        itemBuilder: (ctx, i) {
          final a     = _actividades[i];
          final fecha = (a['fecha'] ?? a['fecha_inicio']) != null
              ? DateTime.tryParse((a['fecha'] ?? a['fecha_inicio']).toString()) : null;
          return Card(margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: AppTheme.alertOrange.withOpacity(0.1),
                      shape: BoxShape.circle),
                  child: const Icon(Icons.event, color: AppTheme.alertOrange, size: 22)),
              title: Text(a['titulo']?.toString() ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a['tipo']?.toString() ?? '',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textMid)),
                if (fecha != null)
                  Text('${fecha.day}/${fecha.month}/${fecha.year}',
                      style: const TextStyle(fontSize: 11,
                          color: AppTheme.alertOrange, fontWeight: FontWeight.w500)),
              ]),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}

// ── Tab Perfil Admin ──────────────────────────────────────
class _TabPerfilAdmin extends StatelessWidget {
  const _TabPerfilAdmin();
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
      leading: const Icon(Icons.people, color: AppTheme.successGreen),
      title: const Text('Gestionar usuarios'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showModalBottomSheet(context: context, isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (_) => const _GestionUsuariosSheet()),
    ),
    ListTile(
      leading: const Icon(Icons.school, color: AppTheme.primaryBlueMid),
      title: const Text('Asignar docente a curso'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showModalBottomSheet(context: context, isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (_) => const _AsignarDocenteSheet()),
    ),
    ListTile(
      leading: const Icon(Icons.how_to_reg, color: AppTheme.successGreen),
      title: const Text('Matricular estudiante'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showModalBottomSheet(context: context, isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (_) => const _MatricularEstudianteSheet()),
    ),
    const Divider(),
    ListTile(
      leading: const Icon(Icons.logout, color: AppTheme.alertRed),
      title: const Text('Cerrar sesión', style: TextStyle(color: AppTheme.alertRed)),
      onTap: () async {
        await context.read<AuthController>().logout();
        if (context.mounted) context.go(AppRouteNames.login);
      },
    ),
  ]);
}

// ── Widgets reutilizables ─────────────────────────────────
class _MsgBox extends StatelessWidget {
  final String msg; final bool isError;
  const _MsgBox({required this.msg, required this.isError});
  @override
  Widget build(BuildContext context) {
    final color = isError ? AppTheme.alertRed : AppTheme.successGreen;
    return Container(
      margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Row(children: [
        Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: TextStyle(color: color, fontSize: 12))),
      ]),
    );
  }
}

class _AdminStat extends StatelessWidget {
  final IconData icon; final String label, valor; final Color color;
  const _AdminStat({required this.icon, required this.label,
      required this.valor, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 22), const Spacer(),
      Text(valor, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMid)),
    ]),
  );
}

class _AdminAction extends StatelessWidget {
  final IconData icon; final String label, subtitle; final Color color; final VoidCallback onTap;
  const _AdminAction({required this.icon, required this.label,
      required this.subtitle, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: Container(width: 44, height: 44,
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 22)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textLight),
      onTap: onTap,
    ),
  );
}