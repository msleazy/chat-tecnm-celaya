import 'package:cloud_firestore/cloud_firestore.dart';

// Representa una conversación entre participantes.
class Chat {
  final String id;
  final List<String> participantes; // UIDs de los participantes.
  final String ultimoMensaje;
  final DateTime fechaUltimoMensaje;

  Chat({
    required this.id,
    required this.participantes,
    required this.ultimoMensaje,
    required this.fechaUltimoMensaje,
  });

  Map<String, dynamic> toMap() {
    return {
      'participantes': participantes,
      'ultimoMensaje': ultimoMensaje,
      'fechaUltimoMensaje': Timestamp.fromDate(fechaUltimoMensaje),
    };
  }

  factory Chat.fromMap(String id, Map<String, dynamic> map) {
    return Chat(
      id: id,
      // Convierte la lista dinámica de Firestore a List<String>.
      participantes: List<String>.from(map['participantes'] ?? []),
      ultimoMensaje: map['ultimoMensaje'] ?? '',
      fechaUltimoMensaje:
          (map['fechaUltimoMensaje'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
