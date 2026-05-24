import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario.dart';

// Este servicio encapsula toda la comunicación con la base de datos Firestore.
class FirestoreService {
  // Instancia de Firestore (el objeto que habla con la base de datos).
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Guarda (o actualiza) el perfil de un usuario.
  // Usamos el UID como ID del documento, dentro de la colección 'users'.
  Future<void> guardarUsuario(Usuario usuario) async {
    await _db
        .collection('users') // El "archivero" de usuarios.
        .doc(usuario.uid) // El documento con id = UID.
        .set(usuario.toMap()); // Escribe los datos. 'set' crea o reemplaza.
  }

  // Lee el perfil de un usuario por su UID.
  // Devuelve null si no existe (usuario nuevo sin perfil aún).
  Future<Usuario?> obtenerUsuario(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return Usuario.fromMap(doc.data()!);
    }
    return null; // No hay perfil guardado todavía.
  }

  // Busca un usuario por su correo institucional.
  // Devuelve el Usuario si existe, o null si no se encuentra.
  Future<Usuario?> buscarUsuarioPorCorreo(String correo) async {
    final query = await _db
        .collection('users')
        .where('correoInstitucional', isEqualTo: correo)
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      return Usuario.fromMap(query.docs.first.data());
    }
    return null;
  }

  // Obtiene un usuario por su UID (lo usaremos para la lista de chats).
  Future<Usuario?> obtenerUsuarioPorUid(String uid) async {
    return obtenerUsuario(uid); // Reutiliza el método que ya tenemos.
  }

  // Actualiza el estado de conexión del usuario.
  // Usa merge para no borrar el resto del perfil.
  Future<void> actualizarPresencia(String uid, bool enLinea) async {
    await _db.collection('users').doc(uid).set({
      'enLinea': enLinea,
      'ultimaConexion': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  // Escucha EN TIEMPO REAL el estado de un usuario (para la barra del chat).
  Stream<Usuario?> escucharUsuario(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return Usuario.fromMap(doc.data()!);
      }
      return null;
    });
  }
}
