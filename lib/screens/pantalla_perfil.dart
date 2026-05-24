import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/usuario.dart';
import 'pantalla_login.dart';

class PantallaPerfil extends StatefulWidget {
  const PantallaPerfil({super.key});

  @override
  State<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends State<PantallaPerfil> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  final TextEditingController _controladorNombre = TextEditingController();
  final TextEditingController _controladorCorreo = TextEditingController();

  bool _esProfesor = false;
  bool _cargando = true; // Empieza cargando los datos existentes.
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos(); // Al abrir, intenta cargar el perfil guardado.
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorCorreo.dispose();
    super.dispose();
  }

  // Carga los datos del perfil desde Firestore (si ya existen).
  void _cargarDatos() async {
    final usuario = _authService.usuarioActual;
    if (usuario != null) {
      final datos = await _firestoreService.obtenerUsuario(usuario.uid);
      if (datos != null) {
        _controladorNombre.text = datos.nombre;
        _controladorCorreo.text = datos.correoInstitucional;
        _esProfesor = datos.esProfesor;
      }
    }
    if (mounted) setState(() => _cargando = false);
  }

  // Guarda el perfil en Firestore.
  void _guardarPerfil() async {
    final usuario = _authService.usuarioActual;
    if (usuario == null) return;

    final nombre = _controladorNombre.text.trim();
    final correo = _controladorCorreo.text.trim();

    // Validación simple.
    if (nombre.isEmpty || correo.isEmpty) {
      _mostrarMensaje('Por favor llena nombre y correo institucional');
      return;
    }
    // Validar que el correo sea institucional (termina en el dominio del Tec).
    if (!correo.endsWith('@itcelaya.edu.mx')) {
      _mostrarMensaje('Usa tu correo institucional (@itcelaya.edu.mx)');
      return;
    }

    setState(() => _guardando = true);

    final nuevoUsuario = Usuario(
      uid: usuario.uid,
      nombre: nombre,
      correoInstitucional: correo,
      telefono: usuario.phoneNumber ?? '',
      esProfesor: _esProfesor,
    );

    try {
      await _firestoreService.guardarUsuario(nuevoUsuario);
      setState(() => _guardando = false);
      _mostrarMensaje('¡Perfil guardado correctamente!');
    } catch (e) {
      setState(() => _guardando = false);
      _mostrarMensaje('Error al guardar: $e');
    }
  }

  void _cerrarSesion() async {
    await _authService.cerrarSesion();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const PantallaLogin()),
      (route) => false,
    );
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final telefono = _authService.usuarioActual?.phoneNumber ?? 'Sin teléfono';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Avatar (por ahora un ícono; la foto real viene en otra fase).
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.teal,
                    child: Icon(Icons.person, size: 60, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  // Mostramos el teléfono (no editable, viene del login).
                  Text(
                    telefono,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  // Campo: nombre.
                  TextField(
                    controller: _controladorNombre,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.badge),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Campo: correo institucional.
                  TextField(
                    controller: _controladorCorreo,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo institucional',
                      hintText: 'tucontrol@itcelaya.edu.mx',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Selector alumno / profesor.
                  SwitchListTile(
                    title: const Text('Soy profesor(a)'),
                    subtitle: const Text('Activa si eres docente del TecNM'),
                    value: _esProfesor,
                    activeColor: Colors.teal,
                    onChanged: (valor) => setState(() => _esProfesor = valor),
                  ),
                  const SizedBox(height: 24),
                  // Botón guardar.
                  _guardando
                      ? const CircularProgressIndicator(color: Colors.teal)
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _guardarPerfil,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Guardar perfil'),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}
