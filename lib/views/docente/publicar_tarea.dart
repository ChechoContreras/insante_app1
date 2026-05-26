// lib/views/docente/publicar_tarea.dart
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/tarea_controller.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';
import '../shared/widgets.dart';

class PublicarTareaView extends StatefulWidget {
  const PublicarTareaView({super.key});
  @override
  State<PublicarTareaView> createState() => _PublicarTareaViewState();
}

class _PublicarTareaViewState extends State<PublicarTareaView> {
  final _formKey      = GlobalKey<FormState>();
  final _tituloCtrl   = TextEditingController();
  final _descCtrl     = TextEditingController();
  final _materiaCtrl  = TextEditingController();
  final _puntajeCtrl  = TextEditingController();

  String    _prioridad = 'media';
  int?      _idCurso;
  DateTime? _fechaEntrega;
  List<int> _etiquetas = [];

  // Archivo adjunto
  File?   _archivoAdjunto;
  String? _archivoNombre;

  List<Map<String, dynamic>> _cursos       = [];
  bool    _loadingCursos = true;
  String? _errorCursos;

  static const _prioridades = ['alta', 'media', 'baja'];
  static const _etiquetasDisp = {
    1: 'Urgente', 2: 'Importante', 3: 'Informativo',
    4: 'Traer material', 5: 'Con firma', 6: 'Recuperación',
  };

  @override
  void initState() { super.initState(); _loadCursos(); }

  @override
  void dispose() {
    _tituloCtrl.dispose(); _descCtrl.dispose();
    _materiaCtrl.dispose(); _puntajeCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCursos() async {
    setState(() { _loadingCursos = true; _errorCursos = null; });
    try {
      final user = context.read<AuthController>().currentUser;
      final rol  = user?.rol ?? '';
      List<dynamic> list = [];

      if (rol == 'administrador') {
        final res  = await ApiService().get(AppConstants.cursos,
            queryParams: {'limit': '100', 'page': '1'})
            .timeout(const Duration(seconds: 10));
        final raw  = res['data'];
        list = (raw is List ? raw : <dynamic>[]) as List<dynamic>;
      } else {
        // Paso 1: obtener id_cursos del docente
        final me = await ApiService().get(AppConstants.usuariosMe)
            .timeout(const Duration(seconds: 10));
        final meData = me['data'] as Map<String, dynamic>? ?? {};
        final ids    = (meData['id_cursos'] as List<dynamic>? ?? [])
            .map((e) => e as int).toList();

        if (ids.isEmpty) {
          setState(() {
            _loadingCursos = false;
            _errorCursos   = 'No tienes cursos asignados.\nContacta al administrador.';
          });
          return;
        }

        // Paso 2: cargar todos EN PARALELO — mucho más rápido
        final resultados = await Future.wait(
          ids.map((id) async {
            try {
              final r = await ApiService()
                  .get('${AppConstants.cursos}/$id')
                  .timeout(const Duration(seconds: 8));
              return r['data'];
            } catch (_) { return null; }
          }),
        );
        for (final d in resultados) {
          if (d is Map<String, dynamic>) list.add(d);
        }
      }

      setState(() {
        _cursos        = list.cast<Map<String, dynamic>>();
        _loadingCursos = false;
        if (_cursos.isEmpty) {
          _errorCursos = 'No hay cursos disponibles.';
        }
      });
    } catch (e) {
      // Timeout u otro error — siempre liberar el loading
      if (mounted) {
        setState(() {
          _loadingCursos = false;
          _errorCursos   = 'Error de conexión. Toca para reintentar.';
        });
      }
    }
  }

  Future<void> _seleccionarArchivo() async {
    final opcion = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: AppTheme.dividerGray,
                  borderRadius: BorderRadius.circular(2))),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Seleccionar archivo adjunto',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
          ListTile(
            leading: const Icon(Icons.image_outlined, color: AppTheme.primaryBlue),
            title: const Text('Imagen (JPG, PNG)'),
            subtitle: const Text('Foto de la guía o ejercicio'),
            onTap: () => Navigator.pop(context, 'imagen'),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined,
                color: AppTheme.alertRed),
            title: const Text('Documento PDF'),
            subtitle: const Text('Guía, taller o lectura'),
            onTap: () => Navigator.pop(context, 'pdf'),
          ),
          if (_archivoAdjunto != null)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppTheme.textMid),
              title: const Text('Quitar adjunto'),
              onTap: () => Navigator.pop(context, 'quitar'),
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );

    if (opcion == null) return;
    if (opcion == 'quitar') {
      setState(() { _archivoAdjunto = null; _archivoNombre = null; });
      return;
    }

    final picker = ImagePicker();
    XFile? picked;
    if (opcion == 'imagen') {
      picked = await picker.pickImage(
          source: ImageSource.gallery, maxWidth: 1920, imageQuality: 85);
    } else {
      picked = await picker.pickMedia();
    }

    if (picked != null && mounted) {
      setState(() {
        _archivoAdjunto = File(picked!.path);
        _archivoNombre  = picked.name;
      });
    }
  }

  Future<void> _pickFecha() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _fechaEntrega = d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_idCurso == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Selecciona un curso'),
        backgroundColor: AppTheme.alertRed,
      ));
      return;
    }
    if (_fechaEntrega == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Selecciona una fecha de entrega'),
        backgroundColor: AppTheme.alertRed,
      ));
      return;
    }

    final ctrl = context.read<TareaController>();
    final ok   = await ctrl.crearTarea(
      titulo:       _tituloCtrl.text.trim(),
      descripcion:  _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      materia:      _materiaCtrl.text.trim(),
      prioridad:    _prioridad,
      idCurso:      _idCurso!,
      fechaEntrega: '${_fechaEntrega!.year}-'
          '${_fechaEntrega!.month.toString().padLeft(2, '0')}-'
          '${_fechaEntrega!.day.toString().padLeft(2, '0')}',
      etiquetas:    _etiquetas,
      archivoPath:  _archivoAdjunto?.path,  // ← archivo adjunto
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Tarea publicada exitosamente'),
        backgroundColor: AppTheme.successGreen,
      ));
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ctrl.error ?? 'Error al publicar tarea'),
        backgroundColor: AppTheme.alertRed,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<TareaController>().loading;

    return Scaffold(
      appBar: const InsanteAppBar(title: 'Publicar tarea'),
      body: LoadingOverlay(
        loading: loading,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [

              // ── Título ────────────────────────────────
              TextFormField(
                controller: _tituloCtrl,
                decoration: const InputDecoration(
                    labelText: 'Título de la tarea *',
                    prefixIcon: Icon(Icons.assignment_outlined)),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),

              // ── Descripción ───────────────────────────
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                    labelText: 'Descripción / instrucciones',
                    prefixIcon: Icon(Icons.article_outlined),
                    alignLabelWithHint: true),
              ),
              const SizedBox(height: 12),

              // ── Materia ───────────────────────────────
              TextFormField(
                controller: _materiaCtrl,
                decoration: const InputDecoration(
                    labelText: 'Materia *',
                    prefixIcon: Icon(Icons.book_outlined),
                    hintText: 'Ej: Matemáticas, Inglés'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),

              // ── Puntaje ───────────────────────────────
              TextFormField(
                controller: _puntajeCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Puntaje máximo (opcional)',
                    prefixIcon: Icon(Icons.star_outline)),
              ),
              const SizedBox(height: 14),

              // ── Prioridad ─────────────────────────────
              const Text('Prioridad *',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              Row(
                children: _prioridades
                    .map((p) => Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 3),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _prioridad = p),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10),
                                decoration: BoxDecoration(
                                  color: _prioridad == p
                                      ? AppTheme.priorityColor(p)
                                      : AppTheme.priorityColor(p)
                                          .withOpacity(0.1),
                                  borderRadius:
                                      BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppTheme.priorityColor(p)),
                                ),
                                child: Column(children: [
                                  Icon(AppTheme.priorityIcon(p),
                                      color: _prioridad == p
                                          ? Colors.white
                                          : AppTheme.priorityColor(p),
                                      size: 18),
                                  Text(AppTheme.priorityLabel(p),
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: _prioridad == p
                                              ? Colors.white
                                              : AppTheme
                                                  .priorityColor(p))),
                                ]),
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 14),

              // ── Curso ─────────────────────────────────
              if (_loadingCursos)
                const Center(child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CircularProgressIndicator()))
              else if (_errorCursos != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.alertRed.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.alertRed.withOpacity(0.3)),
                  ),
                  child: Column(children: [
                    Text(_errorCursos!, style: const TextStyle(
                        color: AppTheme.alertRed, fontSize: 12)),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _loadCursos,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Reintentar'),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryBlue),
                    ),
                  ]),
                )
              else
                DropdownButtonFormField<int>(
                  value: _idCurso,
                  decoration: const InputDecoration(
                      labelText: 'Curso *',
                      prefixIcon: Icon(Icons.school_outlined)),
                  hint: const Text('Selecciona un curso'),
                  items: _cursos
                      .map((c) => DropdownMenuItem(
                            value: c['id_curso'] as int?,
                            child:
                                Text(c['nombre'] as String? ?? ''),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _idCurso = v),
                  validator: (v) =>
                      v == null ? 'Selecciona un curso' : null,
                ),
              const SizedBox(height: 14),

              // ── Fecha entrega ─────────────────────────
              InkWell(
                onTap: _pickFecha,
                child: InputDecorator(
                  decoration: const InputDecoration(
                      labelText: 'Fecha de entrega *',
                      prefixIcon: Icon(Icons.calendar_today)),
                  child: Text(
                    _fechaEntrega == null
                        ? 'Seleccionar fecha'
                        : '${_fechaEntrega!.day}/'
                            '${_fechaEntrega!.month}/'
                            '${_fechaEntrega!.year}',
                    style: TextStyle(
                        color: _fechaEntrega == null
                            ? AppTheme.textLight
                            : AppTheme.textDark),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Etiquetas ─────────────────────────────
              const Text('Etiquetas',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6, runSpacing: 4,
                children: _etiquetasDisp.entries.map((entry) {
                  final sel = _etiquetas.contains(entry.key);
                  return FilterChip(
                    label: Text(entry.value,
                        style: const TextStyle(fontSize: 12)),
                    selected: sel,
                    onSelected: (v) => setState(() {
                      if (v)
                        _etiquetas.add(entry.key);
                      else
                        _etiquetas.remove(entry.key);
                    }),
                    selectedColor: AppTheme.primaryBlue,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                        color: sel ? Colors.white : AppTheme.textMid),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // ── Archivo adjunto ───────────────────────
              const Text('Archivo adjunto (opcional)',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              InkWell(
                onTap: _seleccionarArchivo,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _archivoAdjunto != null
                          ? AppTheme.successGreen
                          : AppTheme.dividerGray,
                    ),
                  ),
                  child: Row(children: [
                    Icon(
                      _archivoAdjunto != null
                          ? Icons.attach_file
                          : Icons.attach_file_outlined,
                      color: _archivoAdjunto != null
                          ? AppTheme.successGreen
                          : AppTheme.textMid,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _archivoAdjunto != null
                            ? _archivoNombre ?? 'Archivo seleccionado'
                            : 'Toca para adjuntar imagen o PDF',
                        style: TextStyle(
                          color: _archivoAdjunto != null
                              ? AppTheme.textDark
                              : AppTheme.textLight,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_archivoAdjunto != null)
                      GestureDetector(
                        onTap: () => setState(() {
                          _archivoAdjunto = null;
                          _archivoNombre  = null;
                        }),
                        child: const Icon(Icons.close,
                            size: 18, color: AppTheme.textMid),
                      ),
                  ]),
                ),
              ),
              // Preview si es imagen
              if (_archivoAdjunto != null &&
                  (_archivoNombre?.toLowerCase().endsWith('.jpg') == true ||
                   _archivoNombre?.toLowerCase().endsWith('.jpeg') == true ||
                   _archivoNombre?.toLowerCase().endsWith('.png') == true)) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(_archivoAdjunto!,
                      height: 120, width: double.infinity,
                      fit: BoxFit.cover),
                ),
              ],
              const SizedBox(height: 28),

              // ── Botón publicar ────────────────────────
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: loading ? null : _submit,
                  icon: const Icon(Icons.send),
                  label: const Text('Publicar tarea'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}