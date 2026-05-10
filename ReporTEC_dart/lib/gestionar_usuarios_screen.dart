import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GestionarUsuariosScreen extends StatefulWidget {
  final Map<String, dynamic> usuario;

  const GestionarUsuariosScreen({super.key, required this.usuario});

  @override
  State<GestionarUsuariosScreen> createState() => _GestionarUsuariosScreenState();
}

class _GestionarUsuariosScreenState extends State<GestionarUsuariosScreen>
    with SingleTickerProviderStateMixin {

  List usuarios = [];
  bool cargando = true;
  String busqueda = "";

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // Tipos de usuario SIN alumno
  final List<String> tipos = ["admin", "jefe", "profesor"];

  final Map<String, Color> tipoColor = {
    "admin": Color(0xFF3949AB),
    "jefe": Color(0xFF00897B),
    "profesor": Color(0xFFE65100),
  };

  final Map<String, IconData> tipoIcono = {
    "admin": Icons.admin_panel_settings,
    "jefe": Icons.business_center,
    "profesor": Icons.school,
  };

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    obtenerUsuarios();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> obtenerUsuarios() async {
    setState(() => cargando = true);
    try {
      var url = Uri.parse("http://10.0.2.2/reportec/get_usuarios.php");
      var response = await http.get(url);
      var data = json.decode(response.body);
      setState(() {
        usuarios = data;
        cargando = false;
      });
      _animController.forward(from: 0);
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  Future<void> eliminarUsuario(int id, String nombre) async {
    // Confirmación antes de eliminar
    bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 10),
            Text("Eliminar usuario"),
          ],
        ),
        content: Text("¿Estás seguro de eliminar a \"$nombre\"? Esta acción no se puede deshacer."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Eliminar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      var url = Uri.parse("http://10.0.2.2/reportec/delete_usuario.php");
      await http.post(url, body: {"id_usuario": id.toString()});
      obtenerUsuarios();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [Icon(Icons.check_circle, color: Colors.white), SizedBox(width: 8), Text("Usuario eliminado")],
            ),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void mostrarFormulario({Map? usuario}) {
    final nombreCtrl = TextEditingController(text: usuario?['nombre'] ?? "");
    final correoCtrl = TextEditingController(text: usuario?['correo'] ?? "");
    final passCtrl = TextEditingController();
    String tipoSeleccionado = usuario?['tipo'] ?? "profesor";

    // Corregir si el tipo guardado era "alumno"
    if (!tipos.contains(tipoSeleccionado)) tipoSeleccionado = "profesor";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: EdgeInsets.only(
              top: 24,
              left: 24,
              right: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Título
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.indigo.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          usuario == null ? Icons.person_add : Icons.edit,
                          color: Colors.indigo,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        usuario == null ? "Nuevo Usuario" : "Editar Usuario",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Campo Nombre
                  _campo(label: "Nombre completo", icono: Icons.person_outline, controller: nombreCtrl),
                  const SizedBox(height: 16),

                  // Campo Correo
                  _campo(label: "Correo electrónico", icono: Icons.email_outlined, controller: correoCtrl, teclado: TextInputType.emailAddress),
                  const SizedBox(height: 16),

                  // Campo Contraseña
                  _campo(
                    label: usuario == null ? "Contraseña" : "Nueva contraseña (opcional)",
                    icono: Icons.lock_outline,
                    controller: passCtrl,
                    oculto: true,
                  ),
                  const SizedBox(height: 16),

                  // Tipo de usuario
                  const Text("Tipo de usuario", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF37474F))),
                  const SizedBox(height: 8),
                  Row(
                    children: tipos.map((t) {
                      final seleccionado = tipoSeleccionado == t;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setModalState(() => tipoSeleccionado = t),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: seleccionado ? tipoColor[t]!.withOpacity(0.15) : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: seleccionado ? tipoColor[t]! : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(tipoIcono[t], color: seleccionado ? tipoColor[t] : Colors.grey, size: 22),
                                const SizedBox(height: 4),
                                Text(
                                  t,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: seleccionado ? tipoColor[t] : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 28),

                  // Botones
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text("Cancelar"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (nombreCtrl.text.isEmpty || correoCtrl.text.isEmpty) return;
                            if (usuario == null && passCtrl.text.isEmpty) return;

                            var url = Uri.parse(usuario == null
                                ? "http://10.0.2.2/reportec/add_usuario.php"
                                : "http://10.0.2.2/reportec/update_usuario.php");

                            var response = await http.post(url, body: {
                              "id_usuario": usuario?['id_usuario']?.toString() ?? "",
                              "nombre": nombreCtrl.text,
                              "correo": correoCtrl.text,
                              "contrasena": passCtrl.text,
                              "tipo": tipoSeleccionado,
                            });

                            var data = json.decode(response.body);
                            if (data["status"] == "success") {
                              Navigator.pop(context);
                              obtenerUsuarios();
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(children: [
                                      const Icon(Icons.check_circle, color: Colors.white),
                                      const SizedBox(width: 8),
                                      Text(usuario == null ? "Usuario creado" : "Usuario actualizado"),
                                    ]),
                                    backgroundColor: Colors.indigo,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: Text(
                            usuario == null ? "Crear usuario" : "Guardar cambios",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 🔹 Campo de texto reutilizable
  Widget _campo({
    required String label,
    required IconData icono,
    required TextEditingController controller,
    bool oculto = false,
    TextInputType teclado = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF37474F))),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            controller: controller,
            obscureText: oculto,
            keyboardType: teclado,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: Icon(icono, color: Colors.indigo, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  List get usuariosFiltrados {
    if (busqueda.isEmpty) return usuarios;
    return usuarios.where((u) =>
      u['nombre'].toString().toLowerCase().contains(busqueda.toLowerCase()) ||
      u['correo'].toString().toLowerCase().contains(busqueda.toLowerCase()) ||
      u['tipo'].toString().toLowerCase().contains(busqueda.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: CustomScrollView(
        slivers: [
          // 🔷 APP BAR
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: Colors.indigo[900],
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                "Gestionar Usuarios",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.indigo[900]!, Colors.indigo[400]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 20, bottom: 50),
                    child: Icon(Icons.group, size: 60, color: Colors.white12),
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // 🔷 BUSCADOR + CONTADOR
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  // Buscador
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => busqueda = v),
                      decoration: InputDecoration(
                        hintText: "Buscar por nombre, correo o tipo...",
                        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Contador
                  Row(
                    children: [
                      Text(
                        "${usuariosFiltrados.length} usuario${usuariosFiltrados.length != 1 ? 's' : ''}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 🔷 LISTA
          cargando
              ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Colors.indigo)))
              : usuariosFiltrados.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_off, size: 60, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            Text("No se encontraron usuarios", style: TextStyle(color: Colors.grey[400])),
                          ],
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) {
                            final u = usuariosFiltrados[i];
                            final tipo = u['tipo'] ?? "profesor";
                            final color = tipoColor[tipo] ?? Colors.grey;
                            final icono = tipoIcono[tipo] ?? Icons.person;
                            final inicial = (u['nombre'] ?? "?")[0].toUpperCase();

                            return FadeTransition(
                              opacity: _fadeAnim,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  leading: CircleAvatar(
                                    backgroundColor: color.withOpacity(0.15),
                                    radius: 26,
                                    child: Text(
                                      inicial,
                                      style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18),
                                    ),
                                  ),
                                  title: Text(
                                    u['nombre'] ?? "",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 2),
                                      Text(u['correo'] ?? "", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(icono, size: 12, color: color),
                                            const SizedBox(width: 4),
                                            Text(tipo, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(Icons.edit_outlined, color: Colors.blue, size: 18),
                                        ),
                                        onPressed: () => mostrarFormulario(usuario: u),
                                      ),
                                      IconButton(
                                        icon: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.red.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                        ),
                                        onPressed: () => eliminarUsuario(
                                          int.tryParse(u['id_usuario'].toString()) ?? 0,
                                          u['nombre'] ?? "",
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: usuariosFiltrados.length,
                        ),
                      ),
                    ),
        ],
      ),

      // 🔷 FAB
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => mostrarFormulario(),
        backgroundColor: Colors.indigo,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text("Nuevo usuario", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}