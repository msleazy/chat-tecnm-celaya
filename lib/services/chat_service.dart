import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mensaje.dart';
import '../models/chat.dart';

// Servicio que maneja toda la lógica de conversaciones y mensajes.
class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Genera un id de chat consistente para dos usuarios.
  // Ordena los UIDs alfabéticamente y los une, así el id es el mismo
  // sin importar quién inicie la conversación.
  String generarChatId(String uid1, String uid2) {
    final lista = [uid1, uid2]..sort(); // El '..sort()' ordena la lista.
    return '${lista[0]}_${lista[1]}';
  }

  // Envía un mensaje. Crea el chat si no existe, y actualiza el último mensaje.
  Future<void> enviarMensaje({
    required String emisorUid,
    required String receptorUid,
    required String texto,
  }) async {
    final chatId = generarChatId(emisorUid, receptorUid);
    final ahora = DateTime.now();

    final chatRef = _db.collection('chats').doc(chatId);

    // 1) Crea o actualiza el documento del chat (datos generales).
    // 'merge: true' actualiza sin borrar lo que ya estaba.
    await chatRef.set({
      'participantes': [emisorUid, receptorUid],
      'ultimoMensaje': texto,
      'fechaUltimoMensaje': Timestamp.fromDate(ahora),
    }, SetOptions(merge: true));

    // 2) Agrega el mensaje a la subcolección 'mensajes'.
    final mensaje = Mensaje(
      id: '', // Firestore le pone id automático con add().
      texto: texto,
      emisorUid: emisorUid,
      fecha: ahora,
    );
    await chatRef.collection('mensajes').add(mensaje.toMap());
  }

  // Envía un mensaje de tipo imagen (foto en Base64).
  Future<void> enviarImagen({
    required String emisorUid,
    required String receptorUid,
    required String imagenBase64,
  }) async {
    final chatId = generarChatId(emisorUid, receptorUid);
    final ahora = DateTime.now();
    final chatRef = _db.collection('chats').doc(chatId);

    // Actualiza el chat. El último mensaje muestra "📷 Foto".
    await chatRef.set({
      'participantes': [emisorUid, receptorUid],
      'ultimoMensaje': '📷 Foto',
      'fechaUltimoMensaje': Timestamp.fromDate(ahora),
    }, SetOptions(merge: true));

    // Agrega el mensaje de imagen a la subcolección.
    await chatRef.collection('mensajes').add({
      'texto': '',
      'emisorUid': emisorUid,
      'fecha': Timestamp.fromDate(ahora),
      'tipo': 'imagen',
      'imagenBase64': imagenBase64,
    });
  }

  // Escucha EN TIEMPO REAL los mensajes de una conversación.
  // Devuelve un Stream: cada vez que hay un mensaje nuevo, lo entrega solo.
  Stream<List<Mensaje>> escucharMensajes(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('mensajes')
        .orderBy('fecha', descending: false) // Más antiguos arriba.
        .snapshots() // ← Esto lo hace "en vivo".
        .map((snapshot) {
          // Convierte cada documento en un objeto Mensaje.
          return snapshot.docs
              .map((doc) => Mensaje.fromMap(doc.id, doc.data()))
              .toList();
        });
  }

  // Escucha EN TIEMPO REAL la lista de chats de un usuario.
  // Para la pantalla de "conversaciones recientes" (req #6).
  Stream<List<Chat>> escucharChats(String uid) {
    return _db
        .collection('chats')
        .where('participantes', arrayContains: uid) // Solo mis chats.
        .orderBy('fechaUltimoMensaje', descending: true) // Recientes arriba.
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Chat.fromMap(doc.id, doc.data()))
              .toList();
        });
  }
}
