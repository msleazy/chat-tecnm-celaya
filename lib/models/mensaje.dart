import 'package:cloud_firestore/cloud_firestore.dart';

// Representa un mensaje dentro de una conversación.
// Puede ser de tipo 'texto' o 'imagen'.
class Mensaje {
  final String id;
  final String texto; // El texto del mensaje (vacío si es imagen).
  final String emisorUid;
  final DateTime fecha;
  final String tipo; // 'texto' o 'imagen'.
  final String imagenBase64; // La imagen en Base64 (vacío si es texto).

  Mensaje({
    required this.id,
    required this.texto,
    required this.emisorUid,
    required this.fecha,
    this.tipo = 'texto', // Por defecto, los mensajes son de texto.
    this.imagenBase64 = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'texto': texto,
      'emisorUid': emisorUid,
      'fecha': Timestamp.fromDate(fecha),
      'tipo': tipo,
      'imagenBase64': imagenBase64,
    };
  }

  factory Mensaje.fromMap(String id, Map<String, dynamic> map) {
    return Mensaje(
      id: id,
      texto: map['texto'] ?? '',
      emisorUid: map['emisorUid'] ?? '',
      fecha: (map['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tipo: map['tipo'] ?? 'texto', // Si no tiene tipo, asumimos texto.
      imagenBase64: map['imagenBase64'] ?? '',
    );
  }
}
