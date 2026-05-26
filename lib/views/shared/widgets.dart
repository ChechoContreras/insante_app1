// lib/views/shared/widgets.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../models/aviso_model.dart';
import '../../models/tarea_model.dart';
import '../../utils/theme.dart';
import '../../utils/constants.dart';

// ── AvisoCard ─────────────────────────────────────────────
class AvisoCard extends StatelessWidget {
  final AvisoModel aviso;
  final VoidCallback? onTap;
  final VoidCallback? onConfirmar;

  const AvisoCard({
    super.key,
    required this.aviso,
    this.onTap,
    this.onConfirmar,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(aviso.prioridad);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header coloreado
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: Row(
                children: [
                  Icon(AppTheme.priorityIcon(aviso.prioridad), color: color, size: 16),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      AppTheme.priorityLabel(aviso.prioridad),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (aviso.esGlobal)
                    _Tag(label: 'Institucional', color: AppTheme.primaryBlue),
                  if (aviso.nombreCurso != null && !aviso.esGlobal)
                    _Tag(label: aviso.nombreCurso!, color: AppTheme.primaryBlueMid),
                  const Spacer(),
                  if (!aviso.leido)
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.alertRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),

            // Contenido
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    aviso.titulo,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    aviso.contenido,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textMid),
                  ),

                  // Etiquetas
                  if (aviso.etiquetas.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 4,
                        children: aviso.etiquetas
                            .map((e) => _Tag(label: e, color: AppTheme.accentYellowDark))
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Row(
                children: [
                  Icon(Icons.person_outline, size: 13, color: AppTheme.textLight),
                  const SizedBox(width: 3),
                  Text(aviso.nombreAutor,
                      style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                  const Spacer(),
                  if (aviso.fechaVencimiento != null)
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 13, color: AppTheme.textLight),
                        const SizedBox(width: 3),
                        Text(
                          DateFormat('d MMM yyyy', 'es').format(aviso.fechaVencimiento!),
                          style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
                        ),
                      ],
                    ),
                  // Adjunto — clickeable para abrir/descargar
                  if (aviso.archivoAdjunto != null)
                    GestureDetector(
                      onTap: () => _AdjuntoHelper.abrir(context, aviso.archivoAdjunto!),
                      child: Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
                        ),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.attach_file, size: 13, color: AppTheme.primaryBlue),
                          SizedBox(width: 3),
                          Text('Adjunto', style: TextStyle(fontSize: 10,
                              color: AppTheme.primaryBlue, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                ],
              ),
            ),

            // Botón confirmar lectura
            if (aviso.requiereConfirmacion && !aviso.confirmado)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onConfirmar,
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Confirmar lectura'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.successGreen,
                      side: const BorderSide(color: AppTheme.successGreen),
                    ),
                  ),
                ),
              ),

            if (aviso.confirmado)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Row(
                  children: const [
                    Icon(Icons.check_circle, color: AppTheme.successGreen, size: 16),
                    SizedBox(width: 4),
                    Text('Lectura confirmada',
                        style: TextStyle(color: AppTheme.successGreen, fontSize: 12)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── TareaCard ─────────────────────────────────────────────
class TareaCard extends StatelessWidget {
  final TareaModel tarea;
  final VoidCallback? onTap;

  const TareaCard({super.key, required this.tarea, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = tarea.vencida ? AppTheme.textLight : AppTheme.priorityColor(tarea.prioridad);
    final dias  = tarea.diasRestantes;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Barra lateral prioridad
              Container(width: 4, height: 60,
                  decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 12),
              // Icono materia
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.assignment_outlined, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tarea.titulo,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('${tarea.materia} · ${tarea.nombreCurso}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMid)),
                    if (tarea.fechaEntrega != null)
                      Text(
                        tarea.vencida
                            ? '⚠ Venció el ${DateFormat('d MMM', 'es').format(tarea.fechaEntrega!)}'
                            : 'Entrega: ${DateFormat('d MMM', 'es').format(tarea.fechaEntrega!)} (${dias! >= 0 ? 'en $dias días' : 'vencida'})',
                        style: TextStyle(
                          fontSize: 11,
                          color: tarea.vencida ? AppTheme.alertRed : color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              // Adjunto tarea
              if (tarea.archivoAdjunto != null)
                GestureDetector(
                  onTap: () => _AdjuntoHelper.abrir(context, tarea.archivoAdjunto!),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
                    ),
                    child: const Icon(Icons.attach_file, size: 16, color: AppTheme.primaryBlue),
                  ),
                ),
              // Badge prioridad
              _PriorityBadge(prioridad: tarea.prioridad, vencida: tarea.vencida),
            ],
          ),
        ),
      ),
    );
  }
}

// ── PriorityBadge ─────────────────────────────────────────
class _PriorityBadge extends StatelessWidget {
  final String prioridad;
  final bool vencida;
  const _PriorityBadge({required this.prioridad, this.vencida = false});

  @override
  Widget build(BuildContext context) {
    if (vencida) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppTheme.textLight.withOpacity(0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text('Vencida',
            style: TextStyle(color: AppTheme.textLight, fontSize: 10)),
      );
    }
    final color = AppTheme.priorityColor(prioridad);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        AppTheme.priorityLabel(prioridad),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── Tag chip pequeño ──────────────────────────────────────
class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
      );
}

// ── AppBar institucional ──────────────────────────────────
class InsanteAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack;

  const InsanteAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) => AppBar(
        title: Text(title),
        leading: showBack ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ) : null,
        actions: actions,
      );

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// ── EmptyState ────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: AppTheme.dividerGray),
            const SizedBox(height: 12),
            Text(message,
                style: const TextStyle(color: AppTheme.textLight, fontSize: 15),
                textAlign: TextAlign.center),
          ],
        ),
      );
}

// ── LoadingOverlay ────────────────────────────────────────
class LoadingOverlay extends StatelessWidget {
  final bool loading;
  final Widget child;
  const LoadingOverlay({super.key, required this.loading, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          child,
          if (loading)
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0x55000000),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      );
}

// ── Helper para abrir adjuntos ────────────────────────────
class _AdjuntoHelper {
  /// Construye la URL completa del adjunto y la abre en el navegador del dispositivo.
  /// Los archivos se sirven en: baseUrl/uploads/nombre_archivo
  static Future<void> abrir(BuildContext context, String nombreArchivo) async {
    // Eliminar la parte /api/v1 para llegar a /uploads
    final base    = AppConstants.baseUrl.replaceAll('/api/v1', '');
    final url     = '$base/uploads/$nombreArchivo';
    final tipo    = _detectarTipo(nombreArchivo);

    // Mostrar bottom sheet con opciones
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: AppTheme.dividerGray,
                  borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              Icon(_tipoIcon(tipo), color: AppTheme.primaryBlue, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Archivo adjunto',
                      style: TextStyle(fontWeight: FontWeight.w700,
                          fontSize: 15, color: AppTheme.primaryBlue)),
                  Text(nombreArchivo,
                      style: const TextStyle(fontSize: 11, color: AppTheme.textMid),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              )),
            ]),
          ),
          const Divider(height: 1),
          // Si es imagen, mostrar preview
          if (tipo == 'imagen')
            Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  url,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image, size: 48, color: AppTheme.textLight)),
                ),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.open_in_browser, color: AppTheme.primaryBlue),
            title: const Text('Abrir en navegador'),
            subtitle: Text(url, style: const TextStyle(fontSize: 10),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () {
              Navigator.pop(_);
              // Copiar URL al portapapeles (url_launcher requiere plugin adicional)
              Clipboard.setData(ClipboardData(text: url));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('URL copiada al portapapeles — pégala en el navegador'),
                  backgroundColor: AppTheme.primaryBlue,
                  duration: Duration(seconds: 4),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  static String _detectarTipo(String nombre) {
    final ext = nombre.split('.').last.toLowerCase();
    if (['jpg','jpeg','png','gif','webp'].contains(ext)) return 'imagen';
    if (ext == 'pdf') return 'pdf';
    if (['doc','docx'].contains(ext)) return 'word';
    if (['xls','xlsx'].contains(ext)) return 'excel';
    if (ext == 'mp4') return 'video';
    return 'otro';
  }

  static IconData _tipoIcon(String tipo) => switch (tipo) {
    'imagen' => Icons.image_outlined,
    'pdf'    => Icons.picture_as_pdf_outlined,
    'word'   => Icons.description_outlined,
    'excel'  => Icons.table_chart_outlined,
    'video'  => Icons.video_file_outlined,
    _        => Icons.attach_file,
  };
}