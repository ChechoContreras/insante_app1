// lib/views/docente/confirmaciones_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/aviso_controller.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class ConfirmacionesView extends StatefulWidget {
  const ConfirmacionesView({super.key});
  @override
  State<ConfirmacionesView> createState() => _ConfirmacionesViewState();
}

class _ConfirmacionesViewState extends State<ConfirmacionesView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<AvisoController>().fetchAvisos());
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AvisoController>();
    final avisosConConfirm = ctrl.avisos
        .where((a) => a.requiereConfirmacion)
        .toList();

    return Scaffold(
      appBar: const InsanteAppBar(title: 'Confirmaciones de lectura'),
      body: avisosConConfirm.isEmpty
          ? const EmptyState(
              icon: Icons.how_to_reg_outlined,
              message: 'Sin avisos que requieran\nconfirmación de lectura')
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: avisosConConfirm.length,
              itemBuilder: (ctx, i) {
                final aviso = avisosConConfirm[i];
                return _ConfirmacionCard(
                  idAviso:  aviso.idAviso,
                  titulo:   aviso.titulo,
                  curso:    aviso.nombreCurso ?? 'Institucional',
                  prioridad: aviso.prioridad,
                  onVerDetalle: () => _verDetalle(ctx, aviso.idAviso),
                );
              },
            ),
    );
  }

  Future<void> _verDetalle(BuildContext context, int idAviso) async {
    final ctrl = context.read<AvisoController>();
    final lecturas = await ctrl.fetchLecturas(idAviso);

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (ctx, scroll) => Column(
          children: [
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.dividerGray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.how_to_reg, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  const Text('Registro de lecturas',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const Spacer(),
                  Text('${lecturas.where((l) => l['fecha_confirmacion'] != null).length}/${lecturas.length}',
                      style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: lecturas.isEmpty
                  ? const Center(child: Text('Sin lecturas registradas'))
                  : ListView.builder(
                      controller: scroll,
                      itemCount: lecturas.length,
                      itemBuilder: (_, i) {
                        final l = lecturas[i];
                        final confirmado = l['confirmado'] == 1 || l['confirmado'] == true || l['fecha_confirmacion'] != null;
                        return ListTile(
                          leading: Icon(
                            confirmado
                            ? Icons.check_circle
                            : l['leido_en'] != null
                                ? Icons.visibility
                                : Icons.radio_button_unchecked,
                            color: confirmado
                            ? AppTheme.successGreen
                            : l['leido_en'] != null
                                ? AppTheme.primaryBlue
                                : AppTheme.textLight,
                          ),
                          title: Text(
                            '${l['nombre'] ?? ''} ${l['apellido'] ?? ''}'.trim().isEmpty
                                ? '—'
                                : '${l['nombre'] ?? ''} ${l['apellido'] ?? ''}'.trim()
                          ),
                          subtitle: Text(
                            confirmado
                                ? 'Confirmado: ${_fmt(l['fecha_confirmacion'])}'
                                : l['leido_en'] != null ? 'Leído: ${_fmt(l["leido_en"])}' : 'Sin leer',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: confirmado
                              ? const Icon(Icons.verified, color: AppTheme.successGreen, size: 16)
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(dynamic fecha) {
    if (fecha == null) return '—';
    try {
      return DateFormat('d MMM · HH:mm', 'es').format(DateTime.parse(fecha.toString()));
    } catch (_) {
      return fecha.toString();
    }
  }
}

class _ConfirmacionCard extends StatelessWidget {
  final int idAviso;
  final String titulo, curso, prioridad;
  final VoidCallback onVerDetalle;
  const _ConfirmacionCard({
    required this.idAviso,
    required this.titulo,
    required this.curso,
    required this.prioridad,
    required this.onVerDetalle,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(prioridad);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12), shape: BoxShape.circle),
          child: Icon(Icons.campaign, color: color, size: 20),
        ),
        title: Text(titulo,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text('Curso: $curso',
            style: const TextStyle(fontSize: 12)),
        trailing: TextButton.icon(
          onPressed: onVerDetalle,
          icon: const Icon(Icons.people, size: 16),
          label: const Text('Ver', style: TextStyle(fontSize: 12)),
        ),
      ),
    );
  }
}