import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'pantalla_codigo.dart';

// Pantalla donde el usuario escribe su número de teléfono.
// Es StatefulWidget porque su contenido cambia (texto, estado de carga).
class PantallaTelefono extends StatefulWidget {
  const PantallaTelefono({super.key});

  @override
  State<PantallaTelefono> createState() => _PantallaTelefonoState();
}

class _PantallaTelefonoState extends State<PantallaTelefono> {
  // Controlador que lee el texto del campo de número.
  final TextEditingController _controladorNumero = TextEditingController();
  // Nuestro servicio de autenticación.
  final AuthService _authService = AuthService();
  // Bandera para mostrar un indicador de carga mientras Firebase responde.
  bool _cargando = false;

  // Buena práctica: liberar el controlador cuando la pantalla se destruye.
  @override
  void dispose() {
    _controladorNumero.dispose();
    super.dispose();
  }

  // Función que se ejecuta al presionar "Enviar código".
  void _enviarCodigo() async {
    final numero = _controladorNumero.text.trim();

    // Validación simple: que no esté vacío.
    if (numero.isEmpty) {
      _mostrarMensaje('Por favor escribe tu número de teléfono');
      return;
    }

    setState(() => _cargando = true); // Mostrar indicador de carga.

    await _authService.verificarTelefono(
      numeroTelefono: numero,
      onCodigoEnviado: (verificationId) {
        setState(() => _cargando = false);
        // Navegamos a la pantalla del código, llevando el verificationId
        // y el número para mostrarlo.
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PantallaCodigo(
              verificationId: verificationId,
              numeroTelefono: numero,
            ),
          ),
        );
      },
      onError: (mensajeError) {
        setState(() => _cargando = false);
        _mostrarMensaje('Error: $mensajeError');
      },
      onVerificacionCompleta: () {
        setState(() => _cargando = false);
        _mostrarMensaje('¡Verificación automática completa!');
      },
    );
  }

  // Helper para mostrar mensajes emergentes (SnackBar) abajo de la pantalla.
  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifica tu teléfono'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0), // Margen interno de 24px.
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.phone_android, size: 80, color: Colors.teal),
            const SizedBox(height: 24),
            const Text(
              'Ingresa tu número de teléfono',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Te enviaremos un código de verificación',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            // Campo de texto para el número.
            TextField(
              controller: _controladorNumero,
              keyboardType: TextInputType.phone, // Teclado numérico.
              decoration: const InputDecoration(
                labelText: 'Número de teléfono',
                hintText: '+524611234567',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Incluye la lada con +52 (ej: +524611234567)',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            // Botón: muestra spinner si está cargando, si no el botón normal.
            _cargando
                ? const CircularProgressIndicator(color: Colors.teal)
                : SizedBox(
                    width: double.infinity, // Ocupa todo el ancho.
                    child: ElevatedButton(
                      onPressed: _enviarCodigo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Enviar código'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
