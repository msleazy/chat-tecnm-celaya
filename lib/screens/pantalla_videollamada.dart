import 'dart:async';
import 'package:flutter/material.dart';

// Pantalla de videollamada SIMULADA (req #9).
// Muestra la interfaz de una llamada sin transmitir video real.
// En producción se integraría un servicio como Agora, Zego o WebRTC.
class PantallaVideollamada extends StatefulWidget {
  final String nombreContacto;

  const PantallaVideollamada({
    super.key,
    required this.nombreContacto,
  });

  @override
  State<PantallaVideollamada> createState() => _PantallaVideollamadaState();
}

class _PantallaVideollamadaState extends State<PantallaVideollamada> {
  bool _enLlamada = false; // false = "Llamando...", true = "En llamada".
  bool _microActivo = true;
  bool _camaraActiva = true;
  int _segundos = 0; // Duración de la llamada.
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Simula que tras 2 segundos el contacto "contesta".
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _enLlamada = true);
      _iniciarCronometro();
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Buena práctica: cancelar el timer al salir.
    super.dispose();
  }

  // Cronómetro que cuenta los segundos de la llamada.
  void _iniciarCronometro() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _segundos++);
    });
  }

  // Formatea los segundos a MM:SS.
  String _formatearDuracion() {
    final minutos = (_segundos ~/ 60).toString().padLeft(2, '0');
    final segs = (_segundos % 60).toString().padLeft(2, '0');
    return '$minutos:$segs';
  }

  // Cuelga la llamada y cierra la pantalla.
  void _colgar() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B3D3A), // Verde oscuro elegante.
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            // Avatar del contacto.
            CircleAvatar(
              radius: 70,
              backgroundColor: Colors.teal,
              child: Text(
                // Primera letra del nombre.
                widget.nombreContacto.isNotEmpty
                    ? widget.nombreContacto[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontSize: 60, color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            // Nombre del contacto.
            Text(
              widget.nombreContacto,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Estado: "Llamando..." o el cronómetro.
            Text(
              _enLlamada ? _formatearDuracion() : 'Llamando...',
              style: const TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const Spacer(), // Empuja los botones hacia abajo.
            // Fila de botones de control.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Botón silenciar micrófono.
                _botonControl(
                  icono: _microActivo ? Icons.mic : Icons.mic_off,
                  color: _microActivo ? Colors.white24 : Colors.white,
                  iconColor: _microActivo ? Colors.white : Colors.black,
                  onTap: () => setState(() => _microActivo = !_microActivo),
                ),
                // Botón colgar (rojo).
                _botonControl(
                  icono: Icons.call_end,
                  color: Colors.red,
                  iconColor: Colors.white,
                  onTap: _colgar,
                  grande: true,
                ),
                // Botón apagar cámara.
                _botonControl(
                  icono: _camaraActiva ? Icons.videocam : Icons.videocam_off,
                  color: _camaraActiva ? Colors.white24 : Colors.white,
                  iconColor: _camaraActiva ? Colors.white : Colors.black,
                  onTap: () => setState(() => _camaraActiva = !_camaraActiva),
                ),
              ],
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // Construye un botón circular de control.
  Widget _botonControl({
    required IconData icono,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
    bool grande = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: grande ? 70 : 60,
        height: grande ? 70 : 60,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Icon(icono, color: iconColor, size: grande ? 34 : 28),
      ),
    );
  }
}
