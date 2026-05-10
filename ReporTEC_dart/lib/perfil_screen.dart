import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'session.dart';
import 'main.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> usuario = Session.getUser() ?? {};

    String nombre = usuario['nombre'] ?? "Usuario";
    String correo = usuario['correo'] ?? "Sin correo";
    String tipo = usuario['tipo'] ?? "N/A";
    String inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : "U";

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text("Mi Perfil"),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.deepPurple,
                    child: Text(inicial, style: const TextStyle(fontSize: 30, color: Colors.white)),
                  ),
                  const SizedBox(height: 10),
                  Text(nombre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(correo, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 10),
                  Chip(label: Text(tipo), backgroundColor: Colors.deepPurple.withOpacity(0.2)),
                ],
              ),
            ),
            const SizedBox(height: 15),
            _card(titulo: "Información general", icon: Icons.person, children: [
              _item("Nombre", nombre),
              _item("Correo", correo),
              _item("Tipo de usuario", tipo),
            ]),
            const SizedBox(height: 15),
            _card(titulo: "Configuración", icon: Icons.settings, children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.deepPurple.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.lock_outline, color: Colors.deepPurple, size: 20),
                ),
                title: const Text("Cambiar contraseña", style: TextStyle(fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                onTap: () => _mostrarCambioContrasena(context, usuario),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.logout, color: Colors.red, size: 20),
                ),
                title: const Text("Cerrar sesión", style: TextStyle(fontWeight: FontWeight.w500, color: Colors.red)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                onTap: () {
                  Session.logout();
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _mostrarCambioContrasena(BuildContext context, Map<String, dynamic> usuario) {
    final actualCtrl = TextEditingController();
    final nuevaCtrl = TextEditingController();
    final confirmarCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CambiarContrasenaSheet(
        usuario: usuario,
        actualCtrl: actualCtrl,
        nuevaCtrl: nuevaCtrl,
        confirmarCtrl: confirmarCtrl,
        onExito: () => _snack(context, "Contraseña actualizada correctamente.", Colors.green),
      ),
    );
  }

  Widget _card({required String titulo, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: Colors.deepPurple),
            const SizedBox(width: 10),
            Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const Divider(),
          ...children,
        ],
      ),
    );
  }

  Widget _item(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(child: Text(titulo)),
        Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    );
  }

  void _snack(BuildContext context, String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }
}

// 🔷 WIDGET SEPARADO para el bottom sheet con su propio estado
class _CambiarContrasenaSheet extends StatefulWidget {
  final Map<String, dynamic> usuario;
  final TextEditingController actualCtrl;
  final TextEditingController nuevaCtrl;
  final TextEditingController confirmarCtrl;
  final VoidCallback onExito;

  const _CambiarContrasenaSheet({
    required this.usuario,
    required this.actualCtrl,
    required this.nuevaCtrl,
    required this.confirmarCtrl,
    required this.onExito,
  });

  @override
  State<_CambiarContrasenaSheet> createState() => _CambiarContrasenaSheetState();
}

class _CambiarContrasenaSheetState extends State<_CambiarContrasenaSheet> {
  bool ocultarActual = true;
  bool ocultarNueva = true;
  bool ocultarConfirmar = true;
  bool guardando = false;
  String? errorMsg; // 🔥 Error visible DENTRO del sheet

  Future<void> _guardar() async {
    // Validaciones locales
    if (widget.actualCtrl.text.isEmpty || widget.nuevaCtrl.text.isEmpty || widget.confirmarCtrl.text.isEmpty) {
      setState(() => errorMsg = "Completa todos los campos.");
      return;
    }
    if (widget.nuevaCtrl.text != widget.confirmarCtrl.text) {
      setState(() => errorMsg = "Las contraseñas nuevas no coinciden.");
      return;
    }
    if (widget.nuevaCtrl.text.length < 6) {
      setState(() => errorMsg = "La contraseña debe tener al menos 6 caracteres.");
      return;
    }

    setState(() { guardando = true; errorMsg = null; });

    try {
      var url = Uri.parse("http://10.0.2.2/reportec/cambiar_contrasena.php");
      var response = await http.post(url, body: {
        "id_usuario": widget.usuario['id_usuario']?.toString() ?? "",
        "contrasena_actual": widget.actualCtrl.text,
        "contrasena_nueva": widget.nuevaCtrl.text,
      });

      var data = json.decode(response.body);

      if (data["status"] == "success") {
        if (mounted) Navigator.pop(context);
        widget.onExito();
      } else if (data["status"] == "wrong_password") {
        setState(() => errorMsg = "La contraseña actual es incorrecta.");
      } else {
        setState(() => errorMsg = "Error al actualizar. Intenta de nuevo.");
      }
    } catch (e) {
      setState(() => errorMsg = "Error de conexión.");
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 24, left: 24, right: 24,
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
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 20),

            // Título
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.deepPurple.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.lock_outline, color: Colors.deepPurple),
              ),
              const SizedBox(width: 12),
              const Text("Cambiar contraseña",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
            ]),
            const SizedBox(height: 24),

            // 🔥 MENSAJE DE ERROR VISIBLE DENTRO DEL SHEET
            if (errorMsg != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(errorMsg!, style: const TextStyle(color: Colors.red, fontSize: 13))),
                ]),
              ),
              const SizedBox(height: 16),
            ],

            _campo(label: "Contraseña actual", controller: widget.actualCtrl, oculto: ocultarActual,
                onToggle: () => setState(() => ocultarActual = !ocultarActual)),
            const SizedBox(height: 16),
            _campo(label: "Nueva contraseña", controller: widget.nuevaCtrl, oculto: ocultarNueva,
                onToggle: () => setState(() => ocultarNueva = !ocultarNueva)),
            const SizedBox(height: 16),
            _campo(label: "Confirmar nueva contraseña", controller: widget.confirmarCtrl, oculto: ocultarConfirmar,
                onToggle: () => setState(() => ocultarConfirmar = !ocultarConfirmar)),
            const SizedBox(height: 28),

            Row(children: [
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
                  onPressed: guardando ? null : _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: guardando
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Guardar", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _campo({required String label, required TextEditingController controller, required bool oculto, required VoidCallback onToggle}) {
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
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.deepPurple, size: 20),
              suffixIcon: IconButton(
                icon: Icon(oculto ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey, size: 20),
                onPressed: onToggle,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}