// lib/models/user_model.dart

class UserModel {
  final int idUsuario;
  final String nombre;
  final String apellido;
  final String email;
  final String? telefono;
  final String rol;
  final String? fotoPerfil;
  final bool activo;

  const UserModel({
    required this.idUsuario,
    required this.nombre,
    required this.apellido,
    required this.email,
    this.telefono,
    required this.rol,
    this.fotoPerfil,
    this.activo = true,
  });

  String get nombreCompleto => '$nombre $apellido';

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        idUsuario:  json['id_usuario']  as int,
        nombre:     json['nombre']      as String,
        apellido:   json['apellido']    as String,
        email:      json['email']       as String,
        telefono:   json['telefono']    as String?,
        rol:        json['rol']         as String,
        fotoPerfil: json['foto_perfil'] as String?,
        activo:     (json['activo'] ?? 1) == 1,
      );

  Map<String, dynamic> toJson() => {
        'id_usuario':  idUsuario,
        'nombre':      nombre,
        'apellido':    apellido,
        'email':       email,
        'telefono':    telefono,
        'rol':         rol,
        'foto_perfil': fotoPerfil,
        'activo':      activo ? 1 : 0,
      };

  UserModel copyWith({
    String? nombre,
    String? apellido,
    String? email,
    String? telefono,
    String? fotoPerfil,
  }) =>
      UserModel(
        idUsuario:  idUsuario,
        nombre:     nombre  ?? this.nombre,
        apellido:   apellido ?? this.apellido,
        email:      email   ?? this.email,
        telefono:   telefono ?? this.telefono,
        rol:        rol,
        fotoPerfil: fotoPerfil ?? this.fotoPerfil,
        activo:     activo,
      );
}
