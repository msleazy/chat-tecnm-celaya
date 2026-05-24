import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Paquete base de Firebase.
import 'firebase_options.dart'; // El archivo que generó flutterfire configure.
import 'screens/pantalla_login.dart';

// main() ahora es 'async' porque inicializar Firebase toma un momento
// y debemos esperar ('await') a que termine antes de arrancar la app.
void main() async {
  // Esta línea asegura que Flutter esté listo antes de hacer cosas async.
  // Es obligatoria cuando usamos 'await' antes de runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa la conexión con Firebase usando la configuración
  // generada automáticamente para tu plataforma (Android).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Una vez Firebase está listo, arrancamos la app.
  runApp(const ChatTecNMApp());
}

class ChatTecNMApp extends StatelessWidget {
  const ChatTecNMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat TecNM Celaya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PantallaLogin(),
    );
  }
}
