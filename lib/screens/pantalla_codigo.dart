import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'pantalla_chats.dart';

// Pantalla donde el usuario escribe el código de 6 dígitos.
// Recibe el 'verificationId' que nos dio Firebase en la pantalla anterior.
class PantallaCodigo extends StatefulWidget {
  final String verificationId; // El id que conecta con el número verificado.
  final String numeroTelefono; // Para mostrarlo en pantalla.

  const PantallaCodigo({
    super.key,
    required this.verificationId,
    required this.numeroTelefono,
  });

  @override
  State<PantallaCodigo> createState() => _PantallaCodigoState();
}

class _PantallaCodigoState extends State<PantallaCodigo> {
  final TextEditingController _controladorCodigo = TextEditingController();
  final AuthService _authService = AuthService();
  bool _cargando = false;

  @override
  void dispose() {
    _controladorCodigo.dispose();
    super.dispose();
  }

  // Se ejecuta al presionar "Verificar".
  void _verificarCodigo() async {
    final codigo = _controladorCodigo.text.trim();

    if (codigo.length < 6) {
      _mostrarMensaje('El código debe tener 6 dígitos');
      return;
    }

    setState(() => _cargando = true);

    try {
      // Usamos el servicio para confirmar el código.
      await _authService.confirmarCodigo(
        verificationId: widget.verificationId,
        codigo: codigo,
      );

      // Si llegamos aquí, ¡el código fue correcto y el usuario está autenticado!
      if (!mounted) return; // Buena práctica: verificar que la pantalla sigue viva.

      // Navegamos a la pantalla de chats y BORRAMOS el historial de navegación
      // (para que el botón atrás no regrese al login).
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const PantallaChats()),
        (route) => false, // Elimina todas las pantallas anteriores.
      );
    } catch (e) {
      // Si el código es incorrecto, Firebase lanza un error.
      setState(() => _cargando = false);
      _mostrarMensaje('Código incorrecto. Intenta de nuevo.');
    }
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifica el código'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sms, size: 80, color: Colors.teal),
            const SizedBox(height: 24),
            const Text(
              'Ingresa el código',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Enviamos un código de 6 dígitos a\n${widget.numeroTelefono}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controladorCodigo,
              keyboardType: TextInputType.number,
              maxLength: 6, // Máximo 6 dígitos.
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: const InputDecoration(
                labelText: 'Código',
                hintText: '••••••',
                border: OutlineInputBorder(),
                counterText: '', // Oculta el contador de caracteres.
              ),
            ),
            const SizedBox(height: 24),
            _cargando
                ? const CircularProgressIndicator(color: Colors.teal)
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _verificarCodigo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Verificar'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
