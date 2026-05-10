import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'session.dart';

class CrearReporteScreen extends StatefulWidget {
  const CrearReporteScreen({super.key});

  @override
  State<CrearReporteScreen> createState() => _CrearReporteScreenState();
}

class _CrearReporteScreenState extends State<CrearReporteScreen>
    with SingleTickerProviderStateMixin {

  final descripcionController = TextEditingController();

  List<Map<String, dynamic>> aulas = [];
  List<Map<String, dynamic>> tipos = [];

  String? aulaSeleccionada;
  String? tipoSeleccionado;

  bool cargandoAulas = true;
  bool cargandoTipos = true;
  bool enviando = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
    cargarAulas();
    cargarTipos();
  }

  @override
  void dispose() {
    _animController.dispose();
    descripcionController.dispose();
    super.dispose();
  }

  Future<void> cargarAulas() async {
    try {
      var url = Uri.parse("http://10.0.2.2/reportec/get_aulas.php");
      var response = await http.get(url);
      var data = json.decode(response.body);
      setState(() {
        aulas = List<Map<String, dynamic>>.from(data);
        cargandoAulas = false;
      });
    } catch (e) {
      setState(() => cargandoAulas = false);
    }
  }

  Future<void> cargarTipos() async {
    try {
      var url = Uri.parse("http://10.0.2.2/reportec/get_tipos.php");
      var response = await http.get(url);
      var data = json.decode(response.body);
      setState(() {
        tipos = List<Map<String, dynamic>>.from(data);
        cargandoTipos = false;
      });
    } catch (e) {
      setState(() => cargandoTipos = false);
    }
  }

  Future<void> enviarReporte() async {
    if (descripcionController.text.trim().isEmpty) {
      _mostrarError("Por favor escribe una descripción.");
      return;
    }
    if (aulaSeleccionada == null) {
      _mostrarError("Selecciona un aula.");
      return;
    }
    if (tipoSeleccionado == null) {
      _mostrarError("Selecciona el tipo de incidencia.");
      return;
    }

    setState(() => enviando = true);

    try {
      Map<String, dynamic> usuario = Session.getUser() ?? {};
      String idUsuario = usuario['id_usuario']?.toString() ?? "";

      var url = Uri.parse("http://10.0.2.2/reportec/crear_reporte.php");
      var response = await http.post(url, body: {
        "descripcion": descripcionController.text.trim(),
        "id_aula": aulaSeleccionada!,
        "id_tipo": tipoSeleccionado!,
        "id_usuario": idUsuario,
      });

      var data = json.decode(response.body);

      if (data["status"] == "success") {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 10),
                  Text("Reporte enviado correctamente"),
                ],
              ),
              backgroundColor: Colors.teal,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          Navigator.pop(context);
        }
      } else {
        _mostrarError("Error al enviar el reporte. Intenta de nuevo.");
      }
    } catch (e) {
      _mostrarError("Error: $e");
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(mensaje)),
          ],
        ),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF1565C0),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                "Nueva Incidencia",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 20, bottom: 50),
                    child: Icon(Icons.edit_document, size: 60, color: Colors.white24),
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    _seccionLabel(icono: Icons.description_outlined, texto: "Descripción de la incidencia"),
                    const SizedBox(height: 8),
                    _campoTexto(
                      controller: descripcionController,
                      hint: "Describe detalladamente el problema...",
                      maxLines: 5,
                    ),

                    const SizedBox(height: 24),

                    _seccionLabel(icono: Icons.meeting_room_outlined, texto: "Aula afectada"),
                    const SizedBox(height: 8),
                    cargandoAulas
                        ? _skeletonLoader()
                        : _dropdown<String>(
                            hint: "Selecciona un aula",
                            value: aulaSeleccionada,
                            items: aulas.map((a) {
                              return DropdownMenuItem<String>(
                                value: a['id_aula'].toString(),
                                child: Text(
                                  "${a['nombre']} — ${a['edificio']}",
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => aulaSeleccionada = val),
                          ),

                    const SizedBox(height: 24),

                    _seccionLabel(icono: Icons.category_outlined, texto: "Tipo de incidencia"),
                    const SizedBox(height: 8),
                    cargandoTipos
                        ? _skeletonLoader()
                        : _dropdown<String>(
                            hint: "Selecciona el tipo",
                            value: tipoSeleccionado,
                            items: tipos.map((t) {
                              return DropdownMenuItem<String>(
                                value: t['id_tipo'].toString(),
                                child: Text(
                                  t['nombre'],
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => tipoSeleccionado = val),
                          ),

                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: enviando ? null : enviarReporte,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          disabledBackgroundColor: Colors.blue[200],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 4,
                          shadowColor: Colors.blue.withOpacity(0.4),
                        ),
                        child: enviando
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.send_rounded, color: Colors.white),
                                  SizedBox(width: 10),
                                  Text(
                                    "Enviar reporte",
                                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _seccionLabel({required IconData icono, required String texto}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icono, color: const Color(0xFF1565C0), size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          texto,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF263238)),
        ),
      ],
    );
  }

  Widget _campoTexto({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 14, color: Color(0xFF263238)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required String hint,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Text(hint, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF1565C0)),
          style: const TextStyle(fontSize: 14, color: Color(0xFF263238)),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _skeletonLoader() {
    return Container(
      height: 52,
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(14)),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1565C0)),
        ),
      ),
    );
  }
}