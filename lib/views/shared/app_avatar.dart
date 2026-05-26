// lib/views/shared/app_avatar.dart
// Widget reutilizable para mostrar foto de perfil en TODA la app
import 'dart:io';
import 'package:flutter/material.dart';
import '../../utils/theme.dart';

/// Muestra foto de perfil: primero archivo local, luego URL de red, luego inicial.
class AppAvatar extends StatelessWidget {
  final String? fotoUrl;    // URL de red (Unsplash, servidor, etc.)
  final String  nombre;     // Para calcular la inicial de fallback
  final double  radius;
  final double  fontSize;
  final File?   localFile;  // Foto recién seleccionada aún no subida

  const AppAvatar({
    super.key,
    required this.nombre,
    this.fotoUrl,
    this.radius   = 20,
    this.fontSize = 16,
    this.localFile,
  });

  @override
  Widget build(BuildContext context) {
    final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U';

    ImageProvider? img;
    if (localFile != null)                                  img = FileImage(localFile!);
    else if (fotoUrl != null && fotoUrl!.trim().isNotEmpty) img = NetworkImage(fotoUrl!);

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.primaryBlue,
      backgroundImage: img,
      onBackgroundImageError: img != null ? (_, __) {} : null,
      child: img != null
          ? null
          : Text(inicial,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              )),
    );
  }
}
