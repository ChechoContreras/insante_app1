import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/notif_controller.dart';
import '../../models/notificacion_model.dart';
import '../../utils/theme.dart';

class NotificacionesView extends StatefulWidget {
  const NotificacionesView({super.key});

  @override
  State<NotificacionesView> createState() => _NotificacionesViewState();
}

class _NotificacionesViewState extends State<NotificacionesView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotifController>().fetchNotificaciones();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Notificaciones'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        actions: [
          Consumer<NotifController>(
            builder: (_, ctrl, __) {
              if (ctrl.noLeidas == 0) return const SizedBox.shrink();
              return TextButton.icon(
                onPressed: () => _marcarTodasLeidas(ctrl),
                icon: const Icon(Icons.done_all, color: AppTheme.gold, size: 18),
                label: Text(
                  'Marcar todas',
                  style: const TextStyle(color: AppTheme.gold, fontSize: 12),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<NotifController>(
        builder: (context, ctrl, _) {
          if (ctrl.loading && ctrl.notificaciones.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.navy),
            );
          }

          if (ctrl.error != null && ctrl.notificaciones.isEmpty) {
            return _ErrorState(
              mensaje: ctrl.error!,
              onRetry: ctrl.fetchNotificaciones,
            );
          }

          if (ctrl.notificaciones.isEmpty) {
            return const _EmptyState();
          }

          return RefreshIndicator(
            color: AppTheme.navy,
            onRefresh: ctrl.fetchNotificaciones,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: ctrl.notificaciones.length,
              itemBuilder: (context, index) {
                final notif = ctrl.notificaciones[index];
                return _NotifCard(
                  notif: notif,
                  onTap: () {
                    if (!notif.leida) {
                      ctrl.marcarLeida(notif.idNotificacion);
                    }
                    _showDetalle(context, notif);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _marcarTodasLeidas(NotifController ctrl) {
    for (final n in ctrl.notificaciones.where((n) => !n.leida)) {
      ctrl.marcarLeida(n.idNotificacion);
    }
  }

  void _showDetalle(BuildContext context, NotificacionModel notif) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetalleSheet(notif: notif),
    );
  }
}

// ─── Card ────────────────────────────────────────────────────────────────────

class _NotifCard extends StatelessWidget {
  final NotificacionModel notif;
  final VoidCallback onTap;

  const _NotifCard({required this.notif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tipoInfo = _tipoInfo(notif.tipo);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: notif.leida ? Colors.white : const Color(0xFFEEF4FF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: notif.leida ? Colors.grey.shade200 : AppTheme.navy.withOpacity(0.3),
            width: notif.leida ? 1 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Indicador izquierdo
            Container(
              width: 4,
              height: 80,
              decoration: BoxDecoration(
                color: notif.leida ? Colors.grey.shade300 : tipoInfo.color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
            ),
            // Ícono tipo
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tipoInfo.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(tipoInfo.icon, color: tipoInfo.color, size: 20),
              ),
            ),
            // Contenido
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12, right: 12, bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notif.titulo,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: notif.leida ? FontWeight.normal : FontWeight.bold,
                              color: AppTheme.navy,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!notif.leida)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 6),
                            decoration: const BoxDecoration(
                              color: AppTheme.navy,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notif.cuerpo,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _TipoBadge(label: tipoInfo.label, color: tipoInfo.color),
                        const Spacer(),
                        Icon(Icons.access_time, size: 11, color: Colors.grey.shade500),
                        const SizedBox(width: 3),
                        Text(
                          _formatFecha(notif.createdAt),
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatFecha(DateTime fecha) {
    final now = DateTime.now();
    final diff = now.difference(fecha);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays == 1) return 'Ayer';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} días';
    return DateFormat('dd/MM/yyyy').format(fecha);
  }

  _TipoInfo _tipoInfo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'aviso':
        return _TipoInfo(Icons.campaign_rounded, AppTheme.navy, 'Aviso');
      case 'tarea':
        return _TipoInfo(Icons.assignment_rounded, const Color(0xFF7B1FA2), 'Tarea');
      case 'mensaje':
        return _TipoInfo(Icons.mail_rounded, const Color(0xFF0277BD), 'Mensaje');
      case 'recordatorio':
        return _TipoInfo(Icons.alarm_rounded, const Color(0xFFE65100), 'Recordatorio');
      case 'sistema':
        return _TipoInfo(Icons.info_rounded, Colors.grey.shade600, 'Sistema');
      default:
        return _TipoInfo(Icons.notifications_rounded, AppTheme.navy, tipo);
    }
  }
}

class _TipoInfo {
  final IconData icon;
  final Color color;
  final String label;
  const _TipoInfo(this.icon, this.color, this.label);
}

// ─── Badge ───────────────────────────────────────────────────────────────────

class _TipoBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _TipoBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ─── Detalle Sheet ───────────────────────────────────────────────────────────

class _DetalleSheet extends StatelessWidget {
  final NotificacionModel notif;

  const _DetalleSheet({required this.notif});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: AppTheme.navy.withOpacity(0.05),
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active_rounded, color: AppTheme.navy, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      notif.titulo,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    notif.cuerpo,
                    style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF333333)),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.category_rounded,
                    label: 'Tipo',
                    value: notif.tipo.toUpperCase(),
                  ),
                  _InfoRow(
                    icon: Icons.calendar_today_rounded,
                    label: 'Fecha',
                    value: DateFormat('EEEE, dd MMMM yyyy – HH:mm', 'es_CO').format(notif.createdAt),
                  ),
                  _InfoRow(
                    icon: notif.leida ? Icons.mark_email_read_rounded : Icons.mark_email_unread_rounded,
                    label: 'Estado',
                    value: notif.leida ? 'Leída' : 'No leída',
                    valueColor: notif.leida ? Colors.green.shade700 : AppTheme.alert,
                  ),
                ],
              ),
            ),
            // Cerrar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Cerrar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.navy.withOpacity(0.6)),
          const SizedBox(width: 10),
          Text('$label: ', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppTheme.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Estados vacío / error ───────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_off_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Sin notificaciones', style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
          const SizedBox(height: 6),
          Text('Estás al día por ahora', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String mensaje;
  final VoidCallback onRetry;

  const _ErrorState({required this.mensaje, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(mensaje, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.navy, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }
}
