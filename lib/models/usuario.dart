import 'package:cloud_firestore/cloud_firestore.dart';

class Usuario {
  final String uid;
  final String nombre;
  final String correoInstitucional;
  final String telefono;
  final String avatarUrl;
  final bool esProfesor;
  final bool enLinea; // NUEVO: si está conectado ahora.
  final DateTime? ultimaConexion; // NUEVO: última vez activo.

  Usuario({
    required this.uid,
    required this.nombre,
    required this.correoInstitucional,
    required this.telefono,
    this.avatarUrl = '',
    this.esProfesor = false,
    this.enLinea = false,
    this.ultimaConexion,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nombre': nombre,
      'correoInstitucional': correoInstitucional,
      'telefono': telefono,
      'avatarUrl': avatarUrl,
      'esProfesor': esProfesor,
      'enLinea': enLinea,
      // Guardamos la fecha como Timestamp (o null si no hay).
      'ultimaConexion': ultimaConexion != null
          ? Timestamp.fromDate(ultimaConexion!)
          : null,
    };
  }

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      uid: map['uid'] ?? '',
      nombre: map['nombre'] ?? '',
      correoInstitucional: map['correoInstitucional'] ?? '',
      telefono: map['telefono'] ?? '',
      avatarUrl: map['avatarUrl'] ?? '',
      esProfesor: map['esProfesor'] ?? false,
      enLinea: map['enLinea'] ?? false,
      ultimaConexion: (map['ultimaConexion'] as Timestamp?)?.toDate(),
    );
  }
}
