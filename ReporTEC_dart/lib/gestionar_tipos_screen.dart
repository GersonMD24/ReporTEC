import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GestionarTiposScreen extends StatefulWidget {
  const GestionarTiposScreen({super.key});

  @override
  State<GestionarTiposScreen> createState() => _GestionarTiposScreenState();
}

class _GestionarTiposScreenState extends State<GestionarTiposScreen>
    with SingleTickerProviderStateMixin {

  List tipos = [];
  List departamentos = [];
  bool cargando = true;
  String busqueda = "";

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<Color> colores = [
    const Color(0xFF667EEA),
    const Color(0xFF11998E),
    const Color(0xFFE88C30),
    const Color(0xFFD14D8C),
    const Color(0xFF6C5CE7),
    const Color(0xFF00B894),
    const Color(0xFFE17055),
    const Color(0xFF0984E3),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    obtenerTipos();
    obtenerDepartamentos();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> obtenerTipos() async {
    setState(() => cargando = true);
    try {
      var url = Uri.parse("http://10.0.2.2/reportec/get_tipos.php");
      var response = await http.get(url);
      var data = json.decode(response.body);
      setState(() {
        tipos = data;
        cargando = false;
      });
      _animController.forward(from: 0);
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  Future<void> obtenerDepartamentos() async {
    try {
      var url = Uri.parse("http://10.0.2.2/reportec/get_departamentos.php");
      var response = await http.get(url);
      var data = json.decode(response.body);
      setState(() => departamentos = data);
    } catch (e) {}
  }

  Future<void> eliminarTipo(int id, String nombre) async {
    bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
          SizedBox(width: 10),
          Text("Eliminar tipo"),
        ]),
        content: Text("¿Eliminar \"$nombre\"? Esta acción no se puede deshacer."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Eliminar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        var url = Uri.parse("http://10.0.2.2/reportec/delete_tipo.php");
        await http.post(url, body: {"id_tipo": id.toString()});
        obtenerTipos();
        if (mounted) _snack("Tipo eliminado correctamente.", Colors.red[700]!);
      } catch (e) {
        if (mounted) _snack("Error al eliminar.", Colors.red);
      }
    }
  }

  void mostrarFormulario({Map? tipo}) {
    final nombreCtrl = TextEditingController(text: tipo?['nombre'] ?? "");
    final descripcionCtrl = TextEditingController(text: tipo?['descripcion'] ?? "");
    String? depSeleccionado;

    if (tipo != null && tipo['id_departamento'] != null) {
      bool existe = departamentos.any((d) => d['id_departamento'].toString() == tipo['id_departamento'].toString());
      if (existe) depSeleccionado = tipo['id_departamento'].toString();
    }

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
              top: 24, left: 24, right: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Center(child: Container(width: 40, height: 4,
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 20),

                  // Título
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFF6C5CE7).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(tipo == null ? Icons.add_circle_outline : Icons.edit_outlined, color: const Color(0xFF6C5CE7)),
                    ),
                    const SizedBox(width: 12),
                    Text(tipo == null ? "Nuevo Tipo" : "Editar Tipo",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                  ]),
                  const SizedBox(height: 24),

                  // Nombre
                  _label("Nombre del tipo"),
                  const SizedBox(height: 6),
                  _campoTexto(controller: nombreCtrl, hint: "Ej. Proyector sin imagen", icono: Icons.label_outline),
                  const SizedBox(height: 16),

                  // Descripción
                  _label("Descripción"),
                  const SizedBox(height: 6),
                  _campoTexto(controller: descripcionCtrl, hint: "Describe el tipo de incidencia...", icono: Icons.description_outlined, maxLines: 3),
                  const SizedBox(height: 16),

                  // Departamento
                  _label("Departamento responsable"),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: depSeleccionado,
                        isExpanded: true,
                        hint: Text("Selecciona un departamento", style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF6C5CE7)),
                        style: const TextStyle(fontSize: 14, color: Color(0xFF263238)),
                        items: departamentos.map<DropdownMenuItem<String>>((d) {
                          return DropdownMenuItem<String>(
                            value: d['id_departamento'].toString(),
                            child: Row(children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: const Color(0xFF6C5CE7).withOpacity(0.15),
                                child: Text((d['nombre'] ?? "?")[0].toUpperCase(),
                                    style: const TextStyle(color: Color(0xFF6C5CE7), fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(d['nombre'] ?? "", overflow: TextOverflow.ellipsis)),
                            ]),
                          );
                        }).toList(),
                        onChanged: (val) => setModalState(() => depSeleccionado = val),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Botones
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
                        onPressed: () async {
                          if (nombreCtrl.text.isEmpty) return;

                          var url = Uri.parse(tipo == null
                              ? "http://10.0.2.2/reportec/add_tipo.php"
                              : "http://10.0.2.2/reportec/update_tipo.php");

                          await http.post(url, body: {
                            "id_tipo": tipo?['id_tipo']?.toString() ?? "",
                            "nombre": nombreCtrl.text,
                            "descripcion": descripcionCtrl.text,
                            "id_departamento": depSeleccionado ?? "",
                          });

                          if (mounted) Navigator.pop(context);
                          obtenerTipos();
                          if (mounted) _snack(tipo == null ? "Tipo creado." : "Tipo actualizado.", const Color(0xFF6C5CE7));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C5CE7),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: Text(tipo == null ? "Crear tipo" : "Guardar cambios",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List get tiposFiltrados {
    if (busqueda.isEmpty) return tipos;
    return tipos.where((t) =>
      (t['nombre'] ?? "").toString().toLowerCase().contains(busqueda.toLowerCase()) ||
      (t['descripcion'] ?? "").toString().toLowerCase().contains(busqueda.toLowerCase())
    ).toList();
  }

  String _nombreDepartamento(dynamic idDep) {
    if (idDep == null) return "Sin departamento";
    var dep = departamentos.firstWhere(
      (d) => d['id_departamento'].toString() == idDep.toString(),
      orElse: () => null,
    );
    return dep?['nombre'] ?? "Sin departamento";
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white),
        const SizedBox(width: 8),
        Expanded(child: Text(msg)),
      ]),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Widget _label(String texto) => Text(texto,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF37474F)));

  Widget _campoTexto({required TextEditingController controller, required String hint, required IconData icono, int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          prefixIcon: Icon(icono, color: const Color(0xFF6C5CE7), size: 20),
          border: InputBorder.none,
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: CustomScrollView(
        slivers: [
          // APP BAR
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: const Color(0xFF6C5CE7),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text("Tipos de Incidencia",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 20, bottom: 50),
                    child: Icon(Icons.category, size: 60, color: Colors.white12),
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // BUSCADOR + CONTADOR
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => busqueda = v),
                      decoration: InputDecoration(
                        hintText: "Buscar tipo de incidencia...",
                        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF6C5CE7)),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Text("${tiposFiltrados.length} tipo${tiposFiltrados.length != 1 ? 's' : ''}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500)),
                  ]),
                ],
              ),
            ),
          ),

          // LISTA
          cargando
              ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Color(0xFF6C5CE7))))
              : tiposFiltrados.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.category_outlined, size: 60, color: Colors.grey[300]),
                          const SizedBox(height: 12),
                          Text("No se encontraron tipos", style: TextStyle(color: Colors.grey[400])),
                        ]),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) {
                            final t = tiposFiltrados[i];
                            final color = colores[i % colores.length];
                            final inicial = (t['nombre'] ?? "?")[0].toUpperCase();
                            final depNombre = t['nombre_departamento'] ?? "Sin departamento";

                            return FadeTransition(
                              opacity: _fadeAnim,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  leading: CircleAvatar(
                                    backgroundColor: color.withOpacity(0.15),
                                    radius: 26,
                                    child: Text(inicial, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
                                  ),
                                  title: Text(t['nombre'] ?? "",
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (t['descripcion'] != null && t['descripcion'].toString().isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(t['descripcion'], style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                            maxLines: 1, overflow: TextOverflow.ellipsis),
                                      ],
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                                          Icon(Icons.apartment, size: 12, color: color),
                                          const SizedBox(width: 4),
                                          Text(depNombre, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                                        ]),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                    IconButton(
                                      icon: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                        child: const Icon(Icons.edit_outlined, color: Colors.blue, size: 18),
                                      ),
                                      onPressed: () => mostrarFormulario(tipo: t),
                                    ),
                                    IconButton(
                                      icon: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                        child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                      ),
                                      onPressed: () => eliminarTipo(
                                        int.tryParse(t['id_tipo'].toString()) ?? 0,
                                        t['nombre'] ?? "",
                                      ),
                                    ),
                                  ]),
                                ),
                              ),
                            );
                          },
                          childCount: tiposFiltrados.length,
                        ),
                      ),
                    ),
        ],
      ),

      // FAB
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => mostrarFormulario(),
        backgroundColor: const Color(0xFF6C5CE7),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Nuevo tipo", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}