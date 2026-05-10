import 'package:flutter/material.dart';
import 'session.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ReportesRecibidosScreen extends StatefulWidget {
  const ReportesRecibidosScreen({super.key});

  @override
  State<ReportesRecibidosScreen> createState() => _ReportesRecibidosScreenState();
}

class _ReportesRecibidosScreenState extends State<ReportesRecibidosScreen> {
  List<Map<String, dynamic>> reportes = [];
  bool isLoading = true;
  String? errorMsg;

  static const String baseUrl = 'http://10.0.2.2/reportec';

  // Estados disponibles
  static const List<Map<String, dynamic>> estados = [
    {'valor': 'Pendiente',   'icono': Icons.hourglass_empty, 'color': Colors.orange},
    {'valor': 'En proceso',  'icono': Icons.autorenew,       'color': Colors.blue},
    {'valor': 'Resuelto',    'icono': Icons.check_circle,    'color': Colors.green},
  ];

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  Future<void> _cargarReportes() async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });

    try {
      final usuario = Session.getUser();
      final int idUsuario =
          int.tryParse(usuario?['id_usuario']?.toString() ?? '0') ?? 0;

      final response = await http.get(
        Uri.parse('$baseUrl/reportes_recibidos.php?id_usuario=$idUsuario'),
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        if (decoded is Map) {
          setState(() {
            errorMsg = decoded['error'] ?? 'Error desconocido';
            isLoading = false;
          });
          return;
        }

        final List<dynamic> data = decoded;
        setState(() {
          reportes = data.cast<Map<String, dynamic>>();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMsg = 'Error al obtener los reportes.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = 'No se pudo conectar al servidor.';
        isLoading = false;
      });
    }
  }

  Future<void> _cambiarEstado(int idIncidencia, String nuevoEstado) async {
    try {
      final usuario = Session.getUser();
      final int idResponsable =
          int.tryParse(usuario?['id_usuario']?.toString() ?? '0') ?? 0;

      final response = await http.post(
        Uri.parse('$baseUrl/actualizar_estatus.php'),
        body: {
          'id_incidencia':  idIncidencia.toString(),
          'id_responsable': idResponsable.toString(),
          'estado':         nuevoEstado,
        },
      );

      final data = json.decode(response.body);

      if (data['status'] == 'success') {
        // Actualizar localmente sin recargar todo
        setState(() {
          final index = reportes.indexWhere(
              (r) => r['id_incidencia'].toString() == idIncidencia.toString());
          if (index != -1) {
            reportes[index]['estado'] = nuevoEstado;
          }
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 10),
                  Text('Estado actualizado a "$nuevoEstado"'),
                ],
              ),
              backgroundColor: Colors.teal,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      } else {
        _mostrarError('No se pudo actualizar el estado.');
      }
    } catch (e) {
      _mostrarError('Error de conexión.');
    }
  }

  void _mostrarDialogoEstado(Map<String, dynamic> reporte) {
    final int idIncidencia =
        int.tryParse(reporte['id_incidencia']?.toString() ?? '0') ?? 0;
    final String estadoActual = reporte['estado'] ?? 'Pendiente';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cambiar estado',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                reporte['tipo_incidencia'] ?? '',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),
              ...estados.map((e) {
                final bool esActual = estadoActual == e['valor'];
                return GestureDetector(
                  onTap: esActual
                      ? null
                      : () {
                          Navigator.pop(context);
                          _cambiarEstado(idIncidencia, e['valor']);
                        },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: esActual
                          ? (e['color'] as Color).withOpacity(0.12)
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(14),
                      border: esActual
                          ? Border.all(color: e['color'] as Color, width: 1.5)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(e['icono'] as IconData,
                            color: e['color'] as Color, size: 22),
                        const SizedBox(width: 14),
                        Text(
                          e['valor'],
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: esActual
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: esActual
                                ? e['color'] as Color
                                : Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        if (esActual)
                          Icon(Icons.check, color: e['color'] as Color),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Color _colorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'en proceso':
        return Colors.blue;
      case 'resuelto':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _iconoEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Icons.hourglass_empty;
      case 'en proceso':
        return Icons.autorenew;
      case 'resuelto':
        return Icons.check_circle;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text(
          'Reportes Recibidos',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.deepOrange,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _cargarReportes,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrange))
          : errorMsg != null
              ? _buildError()
              : reportes.isEmpty
                  ? _buildVacio()
                  : RefreshIndicator(
                      onRefresh: _cargarReportes,
                      color: Colors.deepOrange,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 14),
                        itemCount: reportes.length,
                        itemBuilder: (context, index) {
                          return _buildCard(reportes[index]);
                        },
                      ),
                    ),
    );
  }

  Widget _buildCard(Map<String, dynamic> reporte) {
    final String descripcion = reporte['descripcion'] ?? 'Sin descripción';
    final String aula = reporte['nombre_aula'] ?? 'Desconocida';
    final String edificio = reporte['edificio'] ?? '';
    final String tipo = reporte['tipo_incidencia'] ?? 'Sin tipo';
    final String estado = reporte['estado'] ?? 'Pendiente';
    final String fecha = reporte['datetime'] ?? '';
    final String usuario = reporte['nombre_usuario'] ?? 'Desconocido';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tipo + Estado (tappable)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    tipo,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _mostrarDialogoEstado(reporte),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _colorEstado(estado).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: _colorEstado(estado).withOpacity(0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_iconoEstado(estado),
                            size: 13, color: _colorEstado(estado)),
                        const SizedBox(width: 4),
                        Text(
                          estado,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _colorEstado(estado),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.expand_more,
                            size: 14, color: _colorEstado(estado)),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Descripción
            Text(
              descripcion,
              style:
                  TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.4),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // Quien reportó
            Row(
              children: [
                const Icon(Icons.person_outline,
                    size: 14, color: Colors.deepOrange),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    usuario,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Aula y fecha
            Row(
              children: [
                const Icon(Icons.meeting_room,
                    size: 14, color: Colors.deepOrange),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    edificio.isNotEmpty
                        ? 'Aula $aula — $edificio'
                        : 'Aula $aula',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.access_time,
                    size: 13, color: Colors.black38),
                const SizedBox(width: 3),
                Text(
                  _formatFecha(fecha),
                  style: const TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 60, color: Colors.grey),
          const SizedBox(height: 12),
          Text(errorMsg!,
              style: const TextStyle(color: Colors.black54, fontSize: 14)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _cargarReportes,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
          ),
        ],
      ),
    );
  }

  Widget _buildVacio() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 70, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            'No hay reportes recibidos',
            style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            'Aún no hay incidencias para tu departamento.',
            style: TextStyle(fontSize: 13, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  String _formatFecha(String fecha) {
    if (fecha.isEmpty) return '';
    try {
      final dt = DateTime.parse(fecha); 
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return fecha;
    }
  }
}