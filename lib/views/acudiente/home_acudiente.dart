// lib/views/acudiente/home_acudiente.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/agenda_controller.dart';
import '../../controllers/aviso_controller.dart';
import '../../controllers/mensaje_controller.dart';
import '../../controllers/notif_controller.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../../utils/constants.dart';
import '../shared/widgets.dart';

class HomeAcudiente extends StatefulWidget {
  const HomeAcudiente({super.key});
  @override
  State<HomeAcudiente> createState() => _HomeAcudienteState();
}

class _HomeAcudienteState extends State<HomeAcudiente> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  void _goToTab(int i) => setState(() => _tab = i);

  Future<void> _loadAll() async {
    await Future.wait([
      context.read<AgendaController>().fetchAgenda(),
      context.read<AvisoController>().fetchAvisos(),
      context.read<MensajeController>().fetchRecibidos(),
      context.read<NotifController>().fetchNotificaciones(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final user    = context.watch<AuthController>().currentUser;
    final noLeid  = context.watch<MensajeController>().noLeidos;
    final noNotif = context.watch<NotifController>().noLeidas;

    return Scaffold(
      appBar: _buildAppBar(user?.nombreCompleto ?? '', user?.rol ?? '', noNotif),
      body: IndexedStack(
        index: _tab,
        children: const [
          _TabInicio(),
          _TabAvisos(),
          _TabMensajes(),
          _TabPerfil(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.campaign_outlined),
            activeIcon: Icon(Icons.campaign),
            label: 'Avisos',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: noLeid > 0,
              label: Text('$noLeid'),
              child: const Icon(Icons.mail_outline),
            ),
            activeIcon: Badge(
              isLabelVisible: noLeid > 0,
              label: Text('$noLeid'),
              child: const Icon(Icons.mail),
            ),
            label: 'Mensajes',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(String nombre, String rol, int noNotif) => AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Plataforma Pedagógica',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            Text('INSANTE · Somos todos',
                style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.accentYellow,
                    fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [
          // Notificaciones
          IconButton(
            icon: Badge(
              isLabelVisible: noNotif > 0,
              label: Text('$noNotif'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push(AppRouteNames.notificaciones),
          ),
          // Avatar / perfil
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => context.push(AppRouteNames.perfil),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.accentYellow,
                child: Text(
                  nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color: AppTheme.primaryBlueDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}

// ── Tab Inicio ────────────────────────────────────────────
class _TabInicio extends StatelessWidget {
  const _TabInicio();

  @override
  Widget build(BuildContext context) {
    final agenda = context.watch<AgendaController>();
    final user   = context.watch<AuthController>().currentUser;
    final hoy    = DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'es').format(DateTime.now());

    return RefreshIndicator(
      onRefresh: () => context.read<AgendaController>().fetchAgenda(),
      child: CustomScrollView(
        slivers: [
          // Banner fecha y bienvenida
          SliverToBoxAdapter(
            child: Container(
              color: AppTheme.primaryBlue,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fecha
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accentYellow,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      hoy.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlueDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hola, ${user?.nombre ?? 'Acudiente'} 👋',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Segundo período académico 2026',
                    style: TextStyle(color: AppTheme.accentYellow, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          // Accesos rápidos
          SliverToBoxAdapter(child: _QuickActions()),

          // Urgentes / pendientes
          if (agenda.urgentes.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _SectionHeader(
                icon:  Icons.warning_amber_rounded,
                label: '¡No lo olvides!',
                color: AppTheme.alertRed,
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _AgendaCard(item: agenda.urgentes[i]),
                childCount: agenda.urgentes.length,
              ),
            ),
          ],

          // Agenda general
          SliverToBoxAdapter(
            child: _SectionHeader(
              icon: Icons.event_note,
              label: 'Eventos importantes',
              color: AppTheme.primaryBlue,
            ),
          ),

          agenda.loading
              ? const SliverToBoxAdapter(child: Center(child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator())))
              : agenda.items.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: Text('Sin eventos pendientes')),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => _AgendaCard(item: agenda.items[i]),
                        childCount: agenda.items.take(10).length,
                      ),
                    ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ── Accesos rápidos ───────────────────────────────────────
class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _QAButton(
            icon: Icons.event_note_outlined,
            label: 'Agenda',
            color: AppTheme.primaryBlue,
            onTap: () => context.push(AppRouteNames.agenda),
          ),
          _QAButton(
            icon: Icons.campaign_outlined,
            label: 'Avisos',
            color: AppTheme.alertRed,
            onTap: () => context.push(AppRouteNames.avisos),
          ),
          _QAButton(
            icon: Icons.checklist_outlined,
            label: 'Pendientes',
            color: AppTheme.alertOrange,
            onTap: () => context.push(AppRouteNames.pendientes),
          ),
          _QAButton(
            icon: Icons.mail_outlined,
            label: 'Mensajes',
            color: AppTheme.successGreen,
            // Navega al tab de mensajes (índice 2) en el home
            onTap: () {
              final homeState = context.findAncestorStateOfType<_HomeAcudienteState>();
              if (homeState != null) homeState._goToTab(2);
            },
          ),
        ],
      ),
    );
  }
}

class _QAButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QAButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      );
}

// ── Section header ────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SectionHeader({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        color: color.withOpacity(0.08),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            )),
          ],
        ),
      );
}

// ── Tarjeta de agenda ─────────────────────────────────────
class _AgendaCard extends StatelessWidget {
  final dynamic item; // AgendaItem
  const _AgendaCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(item.prioridad as String?);
    final tipo  = item.tipo as String;
    final fecha = item.fecha as DateTime?;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _AgendaDetalleSheet.mostrar(context, item),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Indicador tipo
              Container(
                width: 4,
                height: 54,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              // Icono tipo
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(_tipoIcon(tipo), color: color, size: 20),
              ),
              const SizedBox(width: 10),
              // Contenido
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.titulo as String,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (item.subtitulo != null)
                      Text(item.subtitulo as String,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textMid)),
                    if (fecha != null)
                      Text(
                        DateFormat('d MMM yyyy', 'es').format(fecha),
                        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
                      ),
                  ],
                ),
              ),
              // Badge prioridad
              if ((item.prioridad as String) == 'alta')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.alertRed,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('URGENTE',
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _tipoIcon(String tipo) {
    switch (tipo) {
      case 'aviso':     return Icons.campaign;
      case 'tarea':     return Icons.assignment;
      case 'actividad': return Icons.event;
      default:          return Icons.circle;
    }
  }
}

// ── Tab Avisos ────────────────────────────────────────────
class _TabAvisos extends StatelessWidget {
  const _TabAvisos();
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AvisoController>();
    return RefreshIndicator(
      onRefresh: () => context.read<AvisoController>().fetchAvisos(),
      child: ctrl.loading && ctrl.avisos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ctrl.avisos.isEmpty
              ? const Center(child: Text('Sin avisos'))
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
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(
                                    content: Text('Lectura confirmada ✓'),
                                    backgroundColor: Color(0xFF2E7D32),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          : null,
                    );
                  },
                ),
    );
  }
}

// ── Tab Mensajes ──────────────────────────────────────────
class _TabMensajes extends StatefulWidget {
  const _TabMensajes();
  @override
  State<_TabMensajes> createState() => _TabMensajesState();
}

class _TabMensajesState extends State<_TabMensajes>
    with SingleTickerProviderStateMixin {
  late TabController _tc;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MensajeController>().fetchRecibidos();
      context.read<MensajeController>().fetchEnviados();
    });
  }

  @override
  void dispose() { _tc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<MensajeController>();
    return Stack(
      children: [
        Column(children: [
        Material(
          color: AppTheme.primaryBlue,
          child: TabBar(
            controller: _tc,
            labelColor: AppTheme.accentYellow,
            unselectedLabelColor: Colors.white60,
            indicatorColor: AppTheme.accentYellow,
            tabs: [
              Tab(icon: const Icon(Icons.inbox), text: 'Bandeja (${ctrl.noLeidos})'),
              const Tab(icon: Icon(Icons.send), text: 'Enviados'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tc,
            children: [
              _MensajesList(mensajes: ctrl.recibidos, enviados: false),
              _MensajesList(mensajes: ctrl.enviados,  enviados: true),
            ],
          ),
        ),
        ]),
        // FAB para nuevo mensaje
        Positioned(
          bottom: 16, right: 16,
          child: FloatingActionButton.extended(
            heroTag: 'fab_mensaje',
            onPressed: () => _NuevoMensajeSheet.mostrar(context),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Nuevo mensaje'),
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _MensajesList extends StatelessWidget {
  final List<dynamic> mensajes;
  final bool enviados;
  const _MensajesList({required this.mensajes, required this.enviados});

  @override
  Widget build(BuildContext context) {
    if (mensajes.isEmpty) {
      return const Center(child: Text('Sin mensajes'));
    }
    return ListView.separated(
      itemCount: mensajes.length,
      separatorBuilder: (_, __) => const Divider(height: 0),
      itemBuilder: (ctx, i) {
        final m = mensajes[i];
        final leido = m.leido as bool;
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: leido ? AppTheme.dividerGray : AppTheme.primaryBlue,
            child: Icon(
              enviados ? Icons.send : Icons.mail,
              color: leido ? AppTheme.textLight : Colors.white,
              size: 18,
            ),
          ),
          title: Text(
            m.asunto as String,
            style: TextStyle(
              fontWeight: leido ? FontWeight.normal : FontWeight.w700,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            enviados
                ? 'Para: ${m.nombreDestinatario ?? ''}'
                : 'De: ${m.nombreRemitente ?? ''}',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: Text(
            _fmtFecha(m.createdAt as DateTime),
            style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
          ),
          onTap: () => _MensajeDetalleSheet.mostrar(
            context, m,
            esEnviado: enviados,
          ),
        );
      },
    );
  }

  String _fmtFecha(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return DateFormat('HH:mm').format(d);
    }
    return DateFormat('dd/MM').format(d);
  }
}

// ── Tab Perfil ────────────────────────────────────────────
class _TabPerfil extends StatelessWidget {
  const _TabPerfil();
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 16),
        _PerfilHeader(),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.event_note, color: AppTheme.primaryBlue),
          title: const Text('Mi Agenda'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRouteNames.agenda),
        ),
        ListTile(
          leading: const Icon(Icons.checklist, color: AppTheme.alertOrange),
          title: const Text('Pendientes'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRouteNames.pendientes),
        ),
        ListTile(
          leading: const Icon(Icons.person, color: AppTheme.primaryBlue),
          title: const Text('Mi Perfil'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRouteNames.perfil),
        ),
        ListTile(
          leading: const Icon(Icons.notifications, color: AppTheme.primaryBlue),
          title: const Text('Notificaciones'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRouteNames.notificaciones),
        ),
        ListTile(
          leading: const Icon(Icons.people, color: AppTheme.primaryBlueMid),
          title: const Text('Mis estudiantes'),
          subtitle: const Text('Ver los estudiantes a tu cargo'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRouteNames.misEstudiantes),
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
      ],
    );
  }
}

class _PerfilHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlueDark, AppTheme.primaryBlueMid],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.accentYellow,
            child: Text(
              user?.nombre.isNotEmpty == true ? user!.nombre[0].toUpperCase() : 'U',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlueDark,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user?.nombreCompleto ?? '',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              Text('Rol: ${_rolLabel(user?.rol)}',
                  style: const TextStyle(color: AppTheme.accentYellow, fontSize: 12)),
              Text(user?.email ?? '',
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  String _rolLabel(String? rol) {
    switch (rol) {
      case 'acudiente':     return 'Acudiente';
      case 'docente':       return 'Docente';
      case 'estudiante':    return 'Estudiante';
      case 'administrador': return 'Administrador';
      default:              return 'Usuario';
    }
  }
}

// ── Sheet: Nuevo mensaje ──────────────────────────────────
class _NuevoMensajeSheet extends StatefulWidget {
  const _NuevoMensajeSheet();

  static void mostrar(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => const _NuevoMensajeSheet(),
    );
  }

  @override
  State<_NuevoMensajeSheet> createState() => _NuevoMensajeSheetState();
}

class _NuevoMensajeSheetState extends State<_NuevoMensajeSheet> {
  final _asuntoCtrl   = TextEditingController();
  final _contenidoCtrl = TextEditingController();

  List<Map<String, dynamic>> _usuarios = [];
  int?    _idDestinatario;
  bool    _loading  = true;
  bool    _sending  = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarUsuarios();
  }

  @override
  void dispose() {
    _asuntoCtrl.dispose(); _contenidoCtrl.dispose(); super.dispose();
  }

  Future<void> _cargarUsuarios() async {
    try {
      final res  = await ApiService().get('/usuarios',
          queryParams: {'limit': '100', 'page': '1'});
      final raw  = res['data'];
      final list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      final me   = context.read<AuthController>().currentUser?.idUsuario;
      setState(() {
        _usuarios = list
            .cast<Map<String, dynamic>>()
            .where((u) => u['id_usuario'] != me)
            .toList();
        _loading  = false;
      });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _enviar() async {
    if (_idDestinatario == null) {
      setState(() => _error = 'Selecciona un destinatario'); return;
    }
    if (_asuntoCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Escribe un asunto'); return;
    }
    if (_contenidoCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Escribe el mensaje'); return;
    }
    setState(() { _sending = true; _error = null; });
    final ok = await context.read<MensajeController>().enviarMensaje(
      idDestinatario: _idDestinatario!,
      asunto:         _asuntoCtrl.text.trim(),
      contenido:      _contenidoCtrl.text.trim(),
    );
    setState(() => _sending = false);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Mensaje enviado'),
        backgroundColor: AppTheme.successGreen,
      ));
    } else {
      setState(() => _error = 'Error al enviar el mensaje');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.75, maxChildSize: 0.95, minChildSize: 0.4,
        expand: false,
        builder: (_, scroll) => Column(children: [
          Container(width: 40, height: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: AppTheme.dividerGray,
                  borderRadius: BorderRadius.circular(2))),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              Icon(Icons.edit_outlined, color: AppTheme.primaryBlue),
              SizedBox(width: 8),
              Text('Nuevo mensaje', style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16,
                  color: AppTheme.primaryBlue)),
            ]),
          ),
          const Divider(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(controller: scroll, padding: const EdgeInsets.all(16), children: [
                    // Destinatario
                    DropdownButtonFormField<int>(
                      value: _idDestinatario,
                      decoration: const InputDecoration(
                          labelText: 'Para *',
                          prefixIcon: Icon(Icons.person_outlined)),
                      hint: const Text('Selecciona destinatario'),
                      items: _usuarios.map((u) => DropdownMenuItem(
                        value: u['id_usuario'] as int?,
                        child: Text(
                          '${u['nombre'] ?? ''} ${u['apellido'] ?? ''} · ${u['rol'] ?? ''}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      )).toList(),
                      onChanged: (v) => setState(() => _idDestinatario = v),
                    ),
                    const SizedBox(height: 12),
                    // Asunto
                    TextFormField(
                      controller: _asuntoCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Asunto *',
                          prefixIcon: Icon(Icons.subject_outlined)),
                    ),
                    const SizedBox(height: 12),
                    // Mensaje
                    TextFormField(
                      controller: _contenidoCtrl,
                      maxLines: 6,
                      decoration: const InputDecoration(
                          labelText: 'Mensaje *',
                          prefixIcon: Icon(Icons.message_outlined),
                          alignLabelWithHint: true),
                    ),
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
                          Text(_error!, style: const TextStyle(
                              color: AppTheme.alertRed, fontSize: 12)),
                        ]),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _sending ? null : _enviar,
                        icon: _sending
                            ? const SizedBox(width: 18, height: 18,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.send),
                        label: const Text('Enviar mensaje'),
                      ),
                    ),
                  ]),
          ),
        ]),
      ),
    );
  }
}

// ── Sheet detalle de ítem de agenda ──────────────────────
class _AgendaDetalleSheet extends StatelessWidget {
  final dynamic item;
  const _AgendaDetalleSheet({required this.item});

  static void mostrar(BuildContext context, dynamic item) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _AgendaDetalleSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tipo      = item.tipo as String;
    final titulo    = item.titulo as String;
    final subtitulo = item.subtitulo as String?;
    final prioridad = item.prioridad as String;
    final fecha     = item.fecha as DateTime?;
    final data      = item.data;
    final color     = AppTheme.priorityColor(prioridad);

    return DraggableScrollableSheet(
      initialChildSize: 0.55, maxChildSize: 0.9, minChildSize: 0.35,
      expand: false,
      builder: (_, scroll) => Column(children: [
        Container(width: 40, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: AppTheme.dividerGray,
                borderRadius: BorderRadius.circular(2))),
        Expanded(child: ListView(controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            // Tipo badge + prioridad
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6)),
                child: Text(_tipoLabel(tipo),
                    style: TextStyle(color: color, fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(6)),
                child: Text(AppTheme.priorityLabel(prioridad),
                    style: const TextStyle(color: Colors.white,
                        fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 10),
            Text(titulo, style: const TextStyle(fontSize: 18,
                fontWeight: FontWeight.w800, color: AppTheme.primaryBlueDark)),
            if (subtitulo != null) ...[
              const SizedBox(height: 4),
              Text(subtitulo, style: const TextStyle(
                  fontSize: 13, color: AppTheme.textMid)),
            ],
            if (fecha != null) ...[
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.calendar_today, size: 14, color: AppTheme.primaryBlue),
                const SizedBox(width: 6),
                Text(DateFormat('d MMM yyyy', 'es').format(fecha),
                    style: TextStyle(fontSize: 13, color: color,
                        fontWeight: FontWeight.w600)),
              ]),
            ],
            // Contenido si es aviso o tarea (data es Map)
            if (data is Map && data['contenido'] != null) ...[
              const Divider(height: 20),
              Text(data['contenido'].toString(),
                  style: const TextStyle(fontSize: 14,
                      color: AppTheme.textMid, height: 1.6)),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        )),
      ]),
    );
  }

  String _tipoLabel(String tipo) => switch (tipo) {
    'aviso'     => 'Aviso',
    'tarea'     => 'Tarea',
    'actividad' => 'Actividad',
    _           => tipo,
  };
}

// ── Sheet detalle de mensaje ──────────────────────────────
class _MensajeDetalleSheet extends StatefulWidget {
  final dynamic mensaje;
  final bool    esEnviado;
  const _MensajeDetalleSheet({required this.mensaje, required this.esEnviado});

  static void mostrar(BuildContext context, dynamic m, {bool esEnviado = false}) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _MensajeDetalleSheet(mensaje: m, esEnviado: esEnviado),
    );
  }

  @override
  State<_MensajeDetalleSheet> createState() => _MensajeDetalleSheetState();
}

class _MensajeDetalleSheetState extends State<_MensajeDetalleSheet> {
  String  _contenido = '';
  bool    _loading   = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final id = widget.mensaje.idMensaje as int;
    // Marcar como leído y obtener contenido completo
    final m = await context.read<MensajeController>().leerMensaje(id);
    if (mounted) {
      setState(() {
        _contenido = m?.contenido ?? widget.mensaje.contenido ?? '';
        _loading   = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final m         = widget.mensaje;
    final asunto    = m.asunto as String? ?? '';
    final createdAt = m.createdAt as DateTime;
    final fmt       = DateFormat('d MMM yyyy · HH:mm', 'es');

    return DraggableScrollableSheet(
      initialChildSize: 0.65, maxChildSize: 0.92, minChildSize: 0.4,
      expand: false,
      builder: (_, scroll) => Column(children: [
        Container(width: 40, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: AppTheme.dividerGray,
                borderRadius: BorderRadius.circular(2))),
        Expanded(child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  // Asunto
                  Text(asunto, style: const TextStyle(fontSize: 17,
                      fontWeight: FontWeight.w800, color: AppTheme.primaryBlueDark)),
                  const SizedBox(height: 8),
                  // Remitente / destinatario
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.dividerGray),
                    ),
                    child: Row(children: [
                      Icon(widget.esEnviado ? Icons.send : Icons.inbox,
                          size: 16, color: AppTheme.primaryBlue),
                      const SizedBox(width: 8),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          widget.esEnviado
                              ? 'Para: ${m.nombreDestinatario}'
                              : 'De: ${m.nombreRemitente}',
                          style: const TextStyle(fontSize: 13,
                              fontWeight: FontWeight.w600, color: AppTheme.textDark),
                        ),
                        Text(fmt.format(createdAt),
                            style: const TextStyle(fontSize: 11,
                                color: AppTheme.textMid)),
                      ]),
                    ]),
                  ),
                  const Divider(height: 20),
                  // Contenido
                  Text(_contenido, style: const TextStyle(fontSize: 14,
                      color: AppTheme.textMid, height: 1.7)),
                  const SizedBox(height: 20),
                  // Responder (solo si es recibido)
                  if (!widget.esEnviado)
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _NuevoMensajeSheet.mostrar(context);
                      },
                      icon: const Icon(Icons.reply),
                      label: const Text('Responder'),
                    ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                ])),
      ]),
    );
  }
}