import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GestionarAulasScreen extends StatefulWidget {
  final Map<String, dynamic> usuario;

  const GestionarAulasScreen({super.key, required this.usuario});

  @override
  State<GestionarAulasScreen> createState() => _GestionarAulasScreenState();
}

class _GestionarAulasScreenState extends State<GestionarAulasScreen>
    with SingleTickerProviderStateMixin {
  List aulas = [];
  bool isLoading = true;
  String busqueda = '';

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  static const String baseUrl = 'http://10.0.2.2/reportec';

  static const Map<String, Color> coloresEdificio = {
    'A': Color(0xFF5C6BC0),
    'B': Color(0xFF26A69A),
    'C': Color(0xFFEF6C00),
    'D': Color(0xFFAB47BC),
    'E': Color(0xFF42A5F5),
    'F': Color(0xFFEC407A),
    'G': Color(0xFF66BB6A),
    'H': Color(0xFF8D6E63),
    'I': Color(0xFF00ACC1),
  };

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
    obtenerAulas();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> obtenerAulas() async {
    setState(() => isLoading = true);
    try {
      var url = Uri.parse('$baseUrl/get_aulas.php');
      var response = await http.get(url);
      var data = json.decode(response.body);
      setState(() {
        aulas = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Color _colorEdificio(String edificio) =>
      coloresEdificio[edificio.toUpperCase()] ?? Colors.grey;

  Map<String, List> _agrupar(List lista) {
    Map<String, List> mapa = {};
    for (var aula in lista) {
      String edificio = aula['edificio'] ?? '?';
      if (!mapa.containsKey(edificio)) mapa[edificio] = [];
      mapa[edificio]!.add(aula);
    }
    return mapa;
  }

  List get _aulasFiltradas {
    if (busqueda.isEmpty) return aulas;
    return aulas.where((a) {
      final nombre = a['nombre']?.toLowerCase() ?? '';
      final edificio = a['edificio']?.toLowerCase() ?? '';
      final q = busqueda.toLowerCase();
      return nombre.contains(q) || edificio.contains(q);
    }).toList();
  }

  void eliminarAula(int id, String nombre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar aula',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('¿Estás seguro que deseas eliminar "$nombre"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      var url = Uri.parse('$baseUrl/delete_aula.php');
      await http.post(url, body: {'id_aula': id.toString()});
      obtenerAulas();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text('Aula eliminada'),
            ]),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void mostrarFormulario({Map? aula}) {
    final nombreCtrl   = TextEditingController(text: aula?['nombre'] ?? '');
    final edificioCtrl = TextEditingController(text: aula?['edificio'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                aula == null ? 'Nueva Aula' : 'Editar Aula',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEF6C00),
                ),
              ),
              const SizedBox(height: 20),

              _campo(
                controller: nombreCtrl,
                label: 'Nombre del aula',
                icono: Icons.meeting_room_outlined,
              ),
              const SizedBox(height: 14),
              _campo(
                controller: edificioCtrl,
                label: 'Edificio (A, B, C...)',
                icono: Icons.apartment_outlined,
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nombreCtrl.text.isEmpty || edificioCtrl.text.isEmpty) return;

                    var url = Uri.parse(aula == null
                        ? '$baseUrl/add_aula.php'
                        : '$baseUrl/update_aula.php');

                    await http.post(url, body: {
                      'id_aula': aula?['id_aula']?.toString() ?? '',
                      'nombre': nombreCtrl.text,
                      'edificio': edificioCtrl.text.toUpperCase(),
                    });

                    if (context.mounted) Navigator.pop(context);
                    obtenerAulas();

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(children: [
                            const Icon(Icons.check_circle, color: Colors.white),
                            const SizedBox(width: 10),
                            Text(aula == null
                                ? 'Aula creada correctamente'
                                : 'Aula actualizada'),
                          ]),
                          backgroundColor: const Color(0xFF26A69A),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF6C00),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 3,
                  ),
                  child: Text(
                    aula == null ? 'Crear aula' : 'Guardar cambios',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campo({
    required TextEditingController controller,
    required String label,
    required IconData icono,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icono, color: const Color(0xFFEF6C00), size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtradas  = _aulasFiltradas;
    final agrupado   = _agrupar(filtradas);
    final edificios  = agrupado.keys.toList()..sort();

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: const Color(0xFFEF6C00),
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Gestionar Aulas',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFEF6C00), Color(0xFFFF8F00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 20, bottom: 40),
                    child: Icon(Icons.meeting_room,
                        size: 55, color: Colors.white24),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: obtenerAulas,
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  children: [
                    // Buscador
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: TextField(
                        onChanged: (v) => setState(() => busqueda = v),
                        decoration: InputDecoration(
                          hintText: 'Buscar aula o edificio...',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon: const Icon(Icons.search,
                              color: Color(0xFFEF6C00)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Text(
                        '${filtradas.length} aula${filtradas.length != 1 ? 's' : ''}',
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                    ]),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),

          isLoading
              ? const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFEF6C00)),
                  ),
                )
              : filtradas.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off,
                                size: 60, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            Text('No se encontraron aulas',
                                style: TextStyle(color: Colors.grey[400])),
                          ],
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, index) {
                            // Construir lista plana: header + cards por edificio
                            List<Widget> items = [];
                            for (var edificio in edificios) {
                              final color = _colorEdificio(edificio);
                              items.add(_headerEdificio(edificio, color,
                                  agrupado[edificio]!.length));
                              for (var aula in agrupado[edificio]!) {
                                items.add(_buildCard(aula, color));
                              }
                            }
                            return items[index];
                          },
                          childCount: edificios.fold<int>(
                              0, (sum, e) => sum + 1 + (agrupado[e]?.length ?? 0)),
                        ),
                      ),
                    ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => mostrarFormulario(),
        backgroundColor: const Color(0xFFEF6C00),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nueva aula',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _headerEdificio(String edificio, Color color, int count) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(Icons.apartment, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Text('Edificio $edificio',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20)),
          child: Text('$count aula${count != 1 ? 's' : ''}',
              style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  Widget _buildCard(Map aula, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: color.withOpacity(0.12), shape: BoxShape.circle),
          child: Icon(Icons.meeting_room, color: color, size: 20),
        ),
        title: Text(aula['nombre'] ?? '',
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87)),
        subtitle: Text('Edificio ${aula['edificio']}',
            style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined,
                  color: Color(0xFF5C6BC0), size: 20),
              onPressed: () => mostrarFormulario(aula: aula),
              tooltip: 'Editar',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.red, size: 20),
              onPressed: () => eliminarAula(
                  int.parse(aula['id_aula'].toString()),
                  aula['nombre'] ?? ''),
              tooltip: 'Eliminar',
            ),
          ],
        ),
      ),
    );
  }
}