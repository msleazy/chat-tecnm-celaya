import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/firestore_service.dart';
import '../models/chat.dart';
import '../models/usuario.dart';
import 'pantalla_perfil.dart';
import 'pantalla_conversacion.dart';

class PantallaChats extends StatefulWidget {
  const PantallaChats({super.key});

  @override
  State<PantallaChats> createState() => _PantallaChatsState();
}

class _PantallaChatsState extends State<PantallaChats>
    with WidgetsBindingObserver {
  final AuthService _authService = AuthService();
  final ChatService _chatService = ChatService();
  final FirestoreService _firestoreService = FirestoreService();

  late final String _miUid;

  @override
  void initState() {
    super.initState();
    _miUid = _authService.usuarioActual!.uid;
    WidgetsBinding.instance.addObserver(this); // Observa el ciclo de vida.
    _firestoreService.actualizarPresencia(_miUid, true); // En línea al entrar.
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _firestoreService.actualizarPresencia(_miUid, false); // Offline al salir.
    super.dispose();
  }

  // Se llama cuando la app pasa a primer/segundo plano.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _firestoreService.actualizarPresencia(_miUid, true); // Volvió: en línea.
    } else if (state == AppLifecycleState.paused) {
      _firestoreService.actualizarPresencia(
        _miUid,
        false,
      ); // Minimizó: offline.
    }
  }

  // Muestra un diálogo para agregar contacto por correo.
  void _dialogoAgregarContacto() {
    final controladorCorreo = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar contacto'),
        content: TextField(
          controller: controladorCorreo,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Correo institucional',
            hintText: 'contacto@itcelaya.edu.mx',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final correo = controladorCorreo.text.trim();
              Navigator.pop(context); // Cierra el diálogo.
              await _buscarYAbrirChat(correo);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            child: const Text('Buscar'),
          ),
        ],
      ),
    );
  }

  // Busca el usuario por correo y abre el chat si existe.
  Future<void> _buscarYAbrirChat(String correo) async {
    final usuario = await _firestoreService.buscarUsuarioPorCorreo(correo);

    if (!mounted) return;

    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró un usuario con ese correo'),
        ),
      );
      return;
    }
    if (usuario.uid == _miUid) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ese eres tú mismo 😅')));
      return;
    }

    // Abre la conversación con el contacto encontrado.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaConversacion(
          receptorUid: usuario.uid,
          receptorNombre: usuario.nombre,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PantallaPerfil()),
              );
            },
          ),
        ],
      ),
      // Lista de conversaciones en tiempo real.
      body: StreamBuilder<List<Chat>>(
        stream: _chatService.escucharChats(_miUid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.teal),
            );
          }
          final chats = snapshot.data ?? [];

          if (chats.isEmpty) {
            return const Center(
              child: Text(
                'No tienes conversaciones aún.\nToca + para agregar un contacto.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              // El otro participante (no yo).
              final otroUid = chat.participantes.firstWhere(
                (uid) => uid != _miUid,
                orElse: () => _miUid,
              );
              return _filaChat(chat, otroUid);
            },
          );
        },
      ),
      // Botón flotante para agregar contacto.
      floatingActionButton: FloatingActionButton(
        onPressed: _dialogoAgregarContacto,
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // Una fila de la lista de conversaciones.
  Widget _filaChat(Chat chat, String otroUid) {
    // FutureBuilder para obtener el nombre del otro usuario.
    return FutureBuilder<Usuario?>(
      future: _firestoreService.obtenerUsuarioPorUid(otroUid),
      builder: (context, snapshot) {
        final nombre = snapshot.data?.nombre ?? 'Usuario';
        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: Colors.teal,
            child: Icon(Icons.person, color: Colors.white),
          ),
          title: Text(nombre),
          subtitle: Text(
            chat.ultimoMensaje,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PantallaConversacion(
                  receptorUid: otroUid,
                  receptorNombre: nombre,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
