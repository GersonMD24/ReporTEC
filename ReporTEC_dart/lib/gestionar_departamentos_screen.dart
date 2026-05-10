import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GestionarDepartamentosScreen extends StatefulWidget {
  final Map<String, dynamic> usuario;

  const GestionarDepartamentosScreen({super.key, required this.usuario});

  @override
  State<GestionarDepartamentosScreen> createState() =>
      _GestionarDepartamentosScreenState();
}

class _GestionarDepartamentosScreenState
    extends State<GestionarDepartamentosScreen>
    with SingleTickerProviderStateMixin {

  List departamentos = [];
  List jefes = [];
  bool cargando = true;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // Colores por departamento (cíclicos)
  final List<Color> colores = [
    Color(0xFF1565C0),
    Color(0xFF00897B),
    Color(0xFFE65100),
    Color(0xFF6A1B9A),
    Color(0xFFC62828),
    Color(0xFF2E7D32),
    Color(0xFF4527A0),
    Color(0xFF00838F),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    obtenerDepartamentos();
    obtenerJefes();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> obtenerDepartamentos() async {
    setState(() => cargando = true);
    try {
      var url = Uri.parse("http://10.0.2.2/reportec/get_departamentos.php");
      var response = await http.get(url);
      var data = json.decode(response.body);
      setState(() {
        departamentos = data;
        cargando = false;
      });
      _animController.forward(from: 0);
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  Future<void> obtenerJefes() async {
    try {
      var url = Uri.parse("http://10.0.2.2/reportec/get_jefes_disponibles.php");
      var response = await http.get(url);
      var data = json.decode(response.body);
      setState(() => jefes = data);
    } catch (e) {}
  }

  Future<void> eliminarDepartamento(int id, String nombre) async {
    bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 10),
            Text("Eliminar departamento"),
          ],
        ),
        content: Text("¿Eliminar \"$nombre\"? Esta acción no se puede deshacer."),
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
      var url = Uri.parse("http://10.0.2.2/reportec/delete_departamento.php");
      await http.post(url, body: {"id_departamento": id.toString()});
      obtenerDepartamentos();
      obtenerJefes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text("Departamento eliminado"),
            ]),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void mostrarFormulario({Map? dep}) {
    final nombreCtrl = TextEditingController(text: dep?['nombre'] ?? "");
    String? jefeSeleccionado;

    if (dep != null && dep['id_jefe'] != null) {
      bool existe = jefes.any((j) => j['id_usuario'].toString() == dep['id_jefe'].toString());
      if (existe) jefeSeleccionado = dep['id_jefe'].toString();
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
                      width: 40, height: 4,
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Título
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blueGrey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(dep == null ? Icons.add_business : Icons.edit, color: Colors.blueGrey[700]),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        dep == null ? "Nuevo Departamento" : "Editar Departamento",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey[900]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Campo nombre
                  const Text("Nombre del departamento",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF37474F))),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: nombreCtrl,
                      style: const TextStyle(fontSize: 14),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.apartment, color: Colors.blueGrey, size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                        hintText: "Ej. Sistemas y Computación",
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Selector de jefe
                  const Text("Jefe de departamento",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF37474F))),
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
                        value: jefeSeleccionado,
                        isExpanded: true,
                        hint: Text("Seleccionar jefe", style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.blueGrey),
                        style: const TextStyle(fontSize: 14, color: Color(0xFF263238)),
                        items: jefes.map<DropdownMenuItem<String>>((j) {
                          return DropdownMenuItem<String>(
                            value: j['id_usuario'].toString(),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Colors.blueGrey.withOpacity(0.15),
                                  child: Text(
                                    (j['nombre'] ?? "?")[0].toUpperCase(),
                                    style: const TextStyle(color: Colors.blueGrey, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(j['nombre'] ?? ""),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) => setModalState(() => jefeSeleccionado = val),
                      ),
                    ),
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
                            if (nombreCtrl.text.isEmpty) return;

                            var url = Uri.parse(dep == null
                                ? "http://10.0.2.2/reportec/add_departamento.php"
                                : "http://10.0.2.2/reportec/update_departamento.php");

                            await http.post(url, body: {
                              "id_departamento": dep?['id_departamento']?.toString() ?? "",
                              "nombre": nombreCtrl.text,
                              "id_jefe": jefeSeleccionado ?? "",
                            });

                            if (mounted) Navigator.pop(context);
                            obtenerDepartamentos();
                            obtenerJefes();

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(children: [
                                    const Icon(Icons.check_circle, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Text(dep == null ? "Departamento creado" : "Departamento actualizado"),
                                  ]),
                                  backgroundColor: Colors.blueGrey[700],
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueGrey[700],
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: Text(
                            dep == null ? "Crear departamento" : "Guardar cambios",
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
            backgroundColor: Colors.blueGrey[900],
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                "Departamentos",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blueGrey[900]!, Colors.blueGrey[500]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 20, bottom: 50),
                    child: Icon(Icons.apartment, size: 60, color: Colors.white12),
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // 🔷 CONTADOR
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                "${departamentos.length} departamento${departamentos.length != 1 ? 's' : ''}",
                style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ),

          // 🔷 LISTA
          cargando
              ? const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator(color: Colors.blueGrey)))
              : departamentos.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.apartment, size: 60, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            Text("No hay departamentos", style: TextStyle(color: Colors.grey[400])),
                          ],
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) {
                            final d = departamentos[i];
                            final color = colores[i % colores.length];
                            final inicial = (d['nombre'] ?? "?")[0].toUpperCase();
                            final tieneJefe = d['nombre_jefe'] != null && d['nombre_jefe'].toString().isNotEmpty;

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
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  leading: CircleAvatar(
                                    backgroundColor: color.withOpacity(0.15),
                                    radius: 26,
                                    child: Text(
                                      inicial,
                                      style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20),
                                    ),
                                  ),
                                  title: Text(
                                    d['nombre'] ?? "",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          tieneJefe ? Icons.person : Icons.person_off_outlined,
                                          size: 13,
                                          color: tieneJefe ? color : Colors.grey,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          tieneJefe ? d['nombre_jefe'] : "Sin jefe asignado",
                                          style: TextStyle(
                                            color: tieneJefe ? Colors.grey[600] : Colors.grey[400],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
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
                                        onPressed: () => mostrarFormulario(dep: d),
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
                                        onPressed: () => eliminarDepartamento(
                                          int.tryParse(d['id_departamento'].toString()) ?? 0,
                                          d['nombre'] ?? "",
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: departamentos.length,
                        ),
                      ),
                    ),
        ],
      ),

      // 🔷 FAB
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => mostrarFormulario(),
        backgroundColor: Colors.blueGrey[700],
        icon: const Icon(Icons.add_business, color: Colors.white),
        label: const Text("Nuevo departamento", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}