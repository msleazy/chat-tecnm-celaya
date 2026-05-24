import 'package:firebase_auth/firebase_auth.dart';

// Este servicio encapsula toda la lógica de autenticación con Firebase.
// La interfaz (pantallas) usará esta clase en vez de llamar a Firebase directo.
class AuthService {
  // Instancia de Firebase Auth (el "objeto" que habla con Firebase).
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Inicia la verificación del número de teléfono.
  // Recibe el número y varias "funciones callback" que se ejecutan
  // según lo que pase (código enviado, error, etc.).
  Future<void> verificarTelefono({
    required String numeroTelefono,
    // Se llama cuando Firebase está listo para que el usuario escriba el código.
    required Function(String verificationId) onCodigoEnviado,
    // Se llama si hay un error.
    required Function(String mensajeError) onError,
    // Se llama si la verificación es automática (en algunos Android).
    required Function() onVerificacionCompleta,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: numeroTelefono, // Debe incluir lada, ej: +524611234567
      // 1) Verificación automática (algunos teléfonos detectan el SMS solos).
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
        onVerificacionCompleta();
      },

      // 2) Si algo falla (número inválido, etc.).
      verificationFailed: (FirebaseAuthException e) {
        onError(e.message ?? 'Error desconocido al verificar el teléfono');
      },

      // 3) Cuando el código fue "enviado" (con número de prueba, está listo).
      // Nos da un 'verificationId' que necesitaremos para confirmar el código.
      codeSent: (String verificationId, int? resendToken) {
        onCodigoEnviado(verificationId);
      },

      // 4) Si pasa mucho tiempo sin recuperar el código automáticamente.
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  // Confirma el código de 6 dígitos que el usuario escribió.
  Future<void> confirmarCodigo({
    required String verificationId,
    required String codigo,
  }) async {
    // Creamos una "credencial" combinando el id de verificación y el código.
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: codigo,
    );
    // Iniciamos sesión con esa credencial.
    await _auth.signInWithCredential(credential);
  }

  // Devuelve el usuario actualmente autenticado (o null si no hay sesión).
  User? get usuarioActual => _auth.currentUser;

  // Cierra la sesión del usuario.
  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }
}
