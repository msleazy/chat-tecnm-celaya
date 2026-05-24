import 'package:flutter/material.dart';
import 'pantalla_chats.dart'; // Importamos la pantalla a la que navegaremos.
import 'pantalla_telefono.dart'; // Importamos la pantalla de teléfono.
import 'pantalla_chats.dart'; // Importamos la pantalla a la que navegaremos.

// Pantalla de inicio / login (por ahora solo un botón de prueba).
class PantallaLogin extends StatelessWidget {
  const PantallaLogin({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat TecNM Celaya'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Center(
        // Column apila widgets verticalmente (uno debajo de otro).
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Centra verticalmente.
          children: [
            const Icon(Icons.school, size: 80, color: Colors.teal),
            const SizedBox(height: 16), // Espacio vertical de 16 píxeles.
            const Text(
              '¡Bienvenido!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Comunidad estudiantil del TecNM Celaya'),
            const SizedBox(height: 32),
            // Botón que nos lleva a la pantalla de chats.
            ElevatedButton(
              onPressed: () {
                // Navigator.push agrega una pantalla nueva encima de la actual.
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PantallaTelefono(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              child: const Text('Comenzar'),
            ),
          ],
        ),
      ),
    );
  }
}
