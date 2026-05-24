import '../services/firestore_service.dart';
import '../models/usuario.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../models/mensaje.dart';
import 'dart:convert'; // Para convertir imagen a Base64.
import 'dart:typed_data'; // Para manejar los bytes de la imagen.
import 'package:image_picker/image_picker.dart';
import 'pantalla_videollamada.dart';

// Pantalla del detalle de una conversación (req #7).
// Recibe con quién estás hablando (su UID y nombre).
class PantallaConversacion extends StatefulWidget {
  final String receptorUid;
  final String receptorNombre;

  const PantallaConversacion({
    super.key,
    required this.receptorUid,
    required this.receptorNombre,
  });

  @override
  State<PantallaConversacion> createState() => _PantallaConversacionState();
}

class _PantallaConversacionState extends State<PantallaConversacion> {
  final AuthService _authService = AuthService();
  final ChatService _chatService = ChatService();
  final TextEditingController _controladorMensaje = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirestoreService _firestoreService = FirestoreService();
  final ImagePicker _selectorImagen = ImagePicker();

  late final String _miUid; // Mi UID (el usuario actual).
  late final String _chatId; // Id de esta conversación.

  @override
  void initState() {
    super.initState();
    _miUid = _authService.usuarioActual!.uid;
    // Calculamos el id del chat con el mismo método del servicio.
    _chatId = _chatService.generarChatId(_miUid, widget.receptorUid);
  }

  @override
  void dispose() {
    _controladorMensaje.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Formatea la hora de última conexión de forma simple.
  String _formatearHora(DateTime fecha) {
    final ahora = DateTime.now();
    final esHoy =
        fecha.day == ahora.day &&
        fecha.month == ahora.month &&
        fecha.year == ahora.year;
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');
    if (esHoy) {
      return 'hoy a las $hora:$minuto';
    } else {
      return '${fecha.day}/${fecha.month} a las $hora:$minuto';
    }
  }

  // Envía el mensaje escrito.
  void _enviar() async {
    final texto = _controladorMensaje.text.trim();
    if (texto.isEmpty) return; // No enviar mensajes vacíos.

    _controladorMensaje.clear(); // Limpia el campo de inmediato.

    await _chatService.enviarMensaje(
      emisorUid: _miUid,
      receptorUid: widget.receptorUid,
      texto: texto,
    );

    // Hace scroll hasta el último mensaje.
    _bajarScroll();
  }

  // Elige una foto de la galería, la comprime, la convierte a Base64 y la envía.
  void _enviarFoto() async {
    // Abre la galería. maxWidth e imageQuality COMPRIMEN la imagen
    // para que no exceda el límite de ~1MB de Firestore.
    final XFile? foto = await _selectorImagen.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800, // Reduce el ancho máximo a 800px.
      imageQuality: 50, // Comprime al 50% de calidad.
    );

    if (foto == null) return; // El usuario canceló.

    // Lee los bytes de la imagen y los convierte a Base64 (texto).
    final Uint8List bytes = await foto.readAsBytes();
    final String base64 = base64Encode(bytes);

    // Validación: si aún pesa demasiado, avisamos.
    if (base64.length > 900000) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La imagen es muy grande, elige una más pequeña'),
        ),
      );
      return;
    }

    await _chatService.enviarImagen(
      emisorUid: _miUid,
      receptorUid: widget.receptorUid,
      imagenBase64: base64,
    );

    _bajarScroll();
  }

  void _bajarScroll() {
    // Espera un instante a que se dibuje el mensaje, luego baja.
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // Botón de videollamada (req #9).
          IconButton(
            icon: const Icon(Icons.videocam),
            tooltip: 'Videollamada',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PantallaVideollamada(
                    nombreContacto: widget.receptorNombre,
                  ),
                ),
              );
            },
          ),
        ],
        // Título con nombre arriba y estado abajo.
        title: StreamBuilder<Usuario?>(
          stream: _firestoreService.escucharUsuario(widget.receptorUid),
          builder: (context, snapshot) {
            final usuario = snapshot.data;
            String estado = '';
            if (usuario != null) {
              if (usuario.enLinea) {
                estado = 'En línea';
              } else if (usuario.ultimaConexion != null) {
                estado = 'Últ. vez ${_formatearHora(usuario.ultimaConexion!)}';
              }
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.receptorNombre,
                  style: const TextStyle(fontSize: 18),
                ),
                if (estado.isNotEmpty)
                  Text(estado, style: const TextStyle(fontSize: 12)),
              ],
            );
          },
        ),
      ),
      body: Column(
        children: [
          // Zona de mensajes (en tiempo real con StreamBuilder).
          Expanded(
            child: StreamBuilder<List<Mensaje>>(
              stream: _chatService.escucharMensajes(_chatId),
              builder: (context, snapshot) {
                // Mientras carga la primera vez.
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.teal),
                  );
                }
                final mensajes = snapshot.data ?? [];

                // Si no hay mensajes todavía.
                if (mensajes.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay mensajes aún.\n¡Envía el primero! 👋',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                // Lista de burbujas de mensajes.
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: mensajes.length,
                  itemBuilder: (context, index) {
                    final mensaje = mensajes[index];
                    final esMio = mensaje.emisorUid == _miUid;
                    return _burbujaMensaje(mensaje, esMio);
                  },
                );
              },
            ),
          ),
          // Campo de escritura + botón enviar.
          _barraEnvio(),
        ],
      ),
    );
  }

  // Construye una burbuja de mensaje.
  // Construye una burbuja de mensaje (texto o imagen).
  Widget _burbujaMensaje(Mensaje mensaje, bool esMio) {
    final esImagen =
        mensaje.tipo == 'imagen' && mensaje.imagenBase64.isNotEmpty;

    return Align(
      alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: esImagen
            ? const EdgeInsets.all(4) // Menos padding si es foto.
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        decoration: BoxDecoration(
          color: esMio ? Colors.teal : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(16),
        ),
        child: esImagen
            // Si es imagen: decodifica el Base64 y muestra la foto.
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  base64Decode(mensaje.imagenBase64),
                  fit: BoxFit.cover,
                ),
              )
            // Si es texto: muestra el texto.
            : Text(
                mensaje.texto,
                style: TextStyle(
                  color: esMio ? Colors.white : Colors.black87,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }

  // Barra inferior para escribir y enviar.
  Widget _barraEnvio() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.grey.shade100,
      child: Row(
        children: [
          // Botón para enviar foto.
          IconButton(
            icon: const Icon(Icons.photo_camera, color: Colors.teal),
            onPressed: _enviarFoto,
          ),
          Expanded(
            child: TextField(
              controller: _controladorMensaje,
              decoration: const InputDecoration(
                hintText: 'Escribe un mensaje...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              // Permite enviar con la tecla Enter del teclado.
              onSubmitted: (_) => _enviar(),
            ),
          ),
          const SizedBox(width: 8),
          // Botón circular de enviar.
          CircleAvatar(
            backgroundColor: Colors.teal,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _enviar,
            ),
          ),
        ],
      ),
    );
  }
}
