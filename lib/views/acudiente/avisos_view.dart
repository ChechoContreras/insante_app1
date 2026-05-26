// lib/views/acudiente/avisos_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/aviso_controller.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class AvisosView extends StatefulWidget {
  const AvisosView({super.key});
  @override
  State<AvisosView> createState() => _AvisosViewState();
}

class _AvisosViewState extends State<AvisosView> {
  String? _filtroPrio;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<AvisoController>().fetchAvisos());
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AvisoController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Avisos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilter,
          ),
        ],
      ),
      body: Column(
        children: [
          // Búsqueda
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar aviso...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          context.read<AvisoController>().fetchAvisos();
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                if (v.length >= 3 || v.isEmpty) {
                  context.read<AvisoController>().fetchAvisos(
                        search: v,
                        prioridad: _filtroPrio,
                      );
                }
              },
            ),
          ),

          // Filtros rápidos prioridad
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _FilterChip(label: 'Todos',   selected: _filtroPrio == null,    onTap: () => _setFiltro(null)),
                _FilterChip(label: '🔴 Alta',  selected: _filtroPrio == 'alta',  onTap: () => _setFiltro('alta'),  color: AppTheme.prioAlta),
                _FilterChip(label: '🟠 Media', selected: _filtroPrio == 'media', onTap: () => _setFiltro('media'), color: AppTheme.prioMedia),
                _FilterChip(label: '🟢 Baja',  selected: _filtroPrio == 'baja',  onTap: () => _setFiltro('baja'),  color: AppTheme.prioBaja),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Lista
          Expanded(
            child: ctrl.loading && ctrl.avisos.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ctrl.avisos.isEmpty
                    ? const EmptyState(
                        icon: Icons.campaign_outlined,
                        message: 'No hay avisos disponibles')
                    : RefreshIndicator(
                        onRefresh: () => ctrl.fetchAvisos(
                          prioridad: _filtroPrio,
                          search: _searchCtrl.text,
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: ctrl.avisos.length + (ctrl.hasMore ? 1 : 0),
                          itemBuilder: (ctx, i) {
                            if (i == ctrl.avisos.length) {
                              ctrl.loadMore(prioridad: _filtroPrio);
                              return const Center(child: CircularProgressIndicator());
                            }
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
                                            backgroundColor: AppTheme.successGreen,
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _setFiltro(String? v) {
    setState(() => _filtroPrio = v);
    context.read<AvisoController>().fetchAvisos(prioridad: v);
  }

  void _showFilter() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filtrar por', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.filter_alt_off),
              title: const Text('Todos'),
              onTap: () { _setFiltro(null); Navigator.pop(context); },
            ),
            ListTile(
              leading: Icon(Icons.priority_high, color: AppTheme.prioAlta),
              title: const Text('Urgente (Alta)'),
              onTap: () { _setFiltro('alta'); Navigator.pop(context); },
            ),
            ListTile(
              leading: Icon(Icons.remove, color: AppTheme.prioMedia),
              title: const Text('Prioridad Media'),
              onTap: () { _setFiltro('media'); Navigator.pop(context); },
            ),
            ListTile(
              leading: Icon(Icons.arrow_downward, color: AppTheme.prioBaja),
              title: const Text('Prioridad Normal (Baja)'),
              onTap: () { _setFiltro('baja'); Navigator.pop(context); },
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: onTap,
          child: Chip(
            label: Text(label,
                style: TextStyle(
                    color: selected ? Colors.white : (color ?? AppTheme.textMid),
                    fontSize: 12)),
            backgroundColor: selected ? (color ?? AppTheme.primaryBlue) : Colors.white,
            side: BorderSide(color: color ?? AppTheme.primaryBlue),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
        ),
      );
}