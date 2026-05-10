import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class AnalyticData {
  final List<MapEntry<String, int>> tiposComunes;
  final List<MapEntry<String, int>> deptoIncidencias;
  final List<MapEntry<String, int>> edificioReportes;
  final List<MapEntry<String, double>> deptoResolucion;
  final int totalIncidencias;
  final int incidenciasResueltas;
  final int incidenciasPendientes;

  AnalyticData({
    required this.tiposComunes,
    required this.deptoIncidencias,
    required this.edificioReportes,
    required this.deptoResolucion,
    required this.totalIncidencias,
    required this.incidenciasResueltas,
    required this.incidenciasPendientes,
  });
}

class AnaliticasScreen extends StatefulWidget {
  const AnaliticasScreen({super.key});

  @override
  State<AnaliticasScreen> createState() => _AnaliticasScreenState();
}

class _AnaliticasScreenState extends State<AnaliticasScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = true;
  String? _error;
  AnalyticData? _data;

  late AnimationController _animCtrl;
  late Animation<double> _anim;

  static const String baseUrl = 'http://10.0.2.2/reportec/analiticas';

  static const List<Color> palette = [
    Color(0xFF5C6BC0),
    Color(0xFF26A69A),
    Color(0xFFEF6C00),
    Color(0xFF8D6E63),
    Color(0xFF42A5F5),
    Color(0xFFAB47BC),
    Color(0xFF66BB6A),
    Color(0xFFEC407A),
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _anim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic);
    _cargarDatos();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    try {
      setState(() { _loading = true; _error = null; });
      final results = await Future.wait([
        _get('$baseUrl/tipos_comunes.php'),
        _get('$baseUrl/depto_incidencias.php'),
        _get('$baseUrl/edificio_reportes.php'),
        _get('$baseUrl/depto_resolucion.php'),
        _get('$baseUrl/resumen.php'),
      ]);

      final tipos = (results[0] as List).map((e) =>
          MapEntry<String, int>(e['nombre'].toString(), int.parse(e['total'].toString()))).toList();
      final deptos = (results[1] as List).map((e) =>
          MapEntry<String, int>(e['nombre'].toString(), int.parse(e['total'].toString()))).toList();
      final edificios = (results[2] as List).map((e) =>
          MapEntry<String, int>(e['edificio'].toString(), int.parse(e['total'].toString()))).toList();
      final resolucion = (results[3] as List).map((e) =>
          MapEntry<String, double>(e['nombre'].toString(), double.parse(e['promedio_horas'].toString()))).toList();
      final resumen = results[4] as Map<String, dynamic>;
      final total    = int.parse(resumen['total'].toString());
      final resueltas = int.parse(resumen['resueltas'].toString());

      setState(() {
        _data = AnalyticData(
          tiposComunes: tipos,
          deptoIncidencias: deptos,
          edificioReportes: edificios,
          deptoResolucion: resolucion,
          totalIncidencias: total,
          incidenciasResueltas: resueltas,
          incidenciasPendientes: total - resueltas,
        );
        _loading = false;
      });
      _animCtrl.forward(from: 0);
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<dynamic> _get(String url) async {
    final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw Exception('Error ${response.statusCode}');
    try { return jsonDecode(response.body); }
    catch (_) { throw Exception('Respuesta inválida:\n$url\n\n${response.body}'); }
  }

  // ── Formato inteligente de tiempo ──
  String _formatTiempo(double horas) {
    if (horas <= 0) return '< 1 min';
    if (horas < 1) {
      final minutos = (horas * 60).round();
      if (minutos == 0) return '< 1 min';
      return '$minutos min';
    } else {
      final h   = horas.floor();
      final min = ((horas - h) * 60).round();
      if (min == 0) return '${h}h';
      return '${h}h ${min}min';
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C6BC0)))
          : _error != null
              ? _buildError()
              : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 130,
                      pinned: true,
                      backgroundColor: const Color(0xFF5C6BC0),
                      iconTheme: const IconThemeData(color: Colors.white),
                      flexibleSpace: FlexibleSpaceBar(
                        title: const Text('Analíticas',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                        background: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF5C6BC0), Color(0xFF7986CB)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: EdgeInsets.only(right: 20, bottom: 40),
                              child: Icon(Icons.bar_chart_rounded,
                                  size: 60, color: Colors.white24),
                            ),
                          ),
                        ),
                      ),
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          onPressed: () { _animCtrl.reset(); _cargarDatos(); },
                        ),
                      ],
                    ),

                    SliverToBoxAdapter(
                      child: FadeTransition(
                        opacity: _anim,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              // KPI cards
                              Row(children: [
                                _cardKpi('Total', _data!.totalIncidencias,
                                    Icons.assignment_outlined, const Color(0xFF5C6BC0)),
                                const SizedBox(width: 10),
                                _cardKpi('Resueltas', _data!.incidenciasResueltas,
                                    Icons.check_circle_outline, const Color(0xFF26A69A)),
                                const SizedBox(width: 10),
                                _cardKpi('Pendientes', _data!.incidenciasPendientes,
                                    Icons.pending_outlined, const Color(0xFFEF6C00)),
                              ]),

                              const SizedBox(height: 20),

                              // Dona
                              _seccion('Estado general', Icons.donut_large_rounded,
                                  const Color(0xFF5C6BC0)),
                              const SizedBox(height: 12),
                              _donaCard(),

                              const SizedBox(height: 20),

                              // Barras horizontales: tipos
                              _seccion('Problemas más frecuentes',
                                  Icons.warning_amber_rounded, const Color(0xFFEF6C00)),
                              const SizedBox(height: 12),
                              _barrasCard(_data!.tiposComunes),

                              const SizedBox(height: 20),

                              // Barras verticales: departamentos
                              _seccion('Incidencias por departamento',
                                  Icons.apartment_rounded, const Color(0xFF5C6BC0)),
                              const SizedBox(height: 12),
                              _barrasVerticalesCard(_data!.deptoIncidencias),

                              const SizedBox(height: 20),

                              // Barras: edificios
                              _seccion('Reportes por edificio',
                                  Icons.location_city_rounded, const Color(0xFF26A69A)),
                              const SizedBox(height: 12),
                              _barrasCard(_data!.edificioReportes
                                  .map((e) => MapEntry('Edificio ${e.key}', e.value))
                                  .toList()),

                              const SizedBox(height: 20),

                              // Barras: resolución
                              _seccion('Tiempo promedio de resolución',
                                  Icons.timer_rounded, const Color(0xFF8D6E63)),
                              const SizedBox(height: 12),
                              _barrasResolucionCard(_data!.deptoResolucion),

                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _cardKpi(String titulo, int valor, IconData icono, Color color) {
    return Expanded(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              '${(valor * _anim.value).round()}',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 2),
            Text(titulo,
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }

  Widget _seccion(String titulo, IconData icono, Color color) {
    return Row(children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icono, color: color, size: 16),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(titulo,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
      ),
    ]);
  }

  Widget _donaCard() {
    final resueltas  = _data!.incidenciasResueltas;
    final pendientes = _data!.incidenciasPendientes;
    final total      = _data!.totalIncidencias;
    final pct        = total > 0 ? resueltas / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDeco(),
      child: Row(children: [
        AnimatedBuilder(
          animation: _anim,
          builder: (_, __) => SizedBox(
            width: 110, height: 110,
            child: CustomPaint(
              painter: _DonaPainter(
                  progreso: pct * _anim.value,
                  colorRelleno: const Color(0xFF26A69A),
                  colorFondo: const Color(0xFFEF6C00)),
              child: Center(
                child: Text(
                  '${(pct * _anim.value * 100).round()}%',
                  style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 18),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 24),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _leyenda(const Color(0xFF26A69A), 'Resueltas', resueltas),
          const SizedBox(height: 12),
          _leyenda(const Color(0xFFEF6C00), 'Pendientes', pendientes),
          const SizedBox(height: 12),
          _leyenda(const Color(0xFF5C6BC0), 'Total', total),
        ]),
      ]),
    );
  }

  Widget _leyenda(Color color, String label, int valor) {
    return Row(children: [
      Container(
          width: 10, height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 8),
      Text('$label: ', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      Text('$valor',
          style: const TextStyle(
              color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
    ]);
  }

  Widget _barrasCard(List<MapEntry<String, int>> datos) {
    if (datos.isEmpty) return _vacio();
    final maxVal = datos.map((e) => e.value).reduce(max).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(),
      child: Column(
        children: datos.asMap().entries.map((entry) {
          final i = entry.key;
          final e = entry.value;
          final color = palette[i % palette.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(
                    child: Text(e.key,
                        style: TextStyle(color: Colors.grey[700], fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                  ),
                  Text('${e.value}',
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ]),
                const SizedBox(height: 6),
                AnimatedBuilder(
                  animation: _anim,
                  builder: (_, __) => Stack(children: [
                    Container(
                        height: 8,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4))),
                    FractionallySizedBox(
                      widthFactor: (e.value / maxVal) * _anim.value,
                      child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                    color: color.withOpacity(0.3),
                                    blurRadius: 4)
                              ])),
                    ),
                  ]),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _barrasVerticalesCard(List<MapEntry<String, int>> datos) {
    if (datos.isEmpty) return _vacio();
    final maxVal = datos.map((e) => e.value).reduce(max).toDouble();
    const barH  = 130.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: _cardDeco(),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: datos.asMap().entries.map((entry) {
            final i     = entry.key;
            final e     = entry.value;
            final color = palette[i % palette.length];
            final ratio = maxVal > 0 ? e.value / maxVal : 0.0;

            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${e.value}',
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                  const SizedBox(height: 4),
                  AnimatedBuilder(
                    animation: _anim,
                    builder: (_, __) => Container(
                      width: 36,
                      height: barH * ratio * _anim.value,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8)),
                        boxShadow: [
                          BoxShadow(
                              color: color.withOpacity(0.3), blurRadius: 6)
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 64,
                    child: Text(e.key,
                        style: TextStyle(color: Colors.grey[600], fontSize: 10),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _barrasResolucionCard(List<MapEntry<String, double>> datos) {
    if (datos.isEmpty) return _vacio();
    final maxVal = datos.map((e) => e.value).reduce(max);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(),
      child: Column(
        children: datos.asMap().entries.map((entry) {
          final i     = entry.key;
          final e     = entry.value;
          final color = palette[(i + 3) % palette.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(
                    child: Text(e.key,
                        style: TextStyle(color: Colors.grey[700], fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                  ),
                  // ✅ Formato inteligente hrs/min
                  Text(
                    _formatTiempo(e.value),
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                ]),
                const SizedBox(height: 6),
                AnimatedBuilder(
                  animation: _anim,
                  builder: (_, __) => Stack(children: [
                    Container(
                        height: 8,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4))),
                    FractionallySizedBox(
                      widthFactor: (e.value / maxVal) * _anim.value,
                      child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                    color: color.withOpacity(0.3),
                                    blurRadius: 4)
                              ])),
                    ),
                  ]),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  BoxDecoration _cardDeco() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      );

  Widget _vacio() => Container(
        padding: const EdgeInsets.all(20),
        decoration: _cardDeco(),
        child: Center(
          child: Text('Sin datos disponibles',
              style: TextStyle(color: Colors.grey[400])),
        ),
      );

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.cloud_off, size: 70, color: Colors.grey),
          const SizedBox(height: 20),
          Text(_error ?? 'Error desconocido',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 25),
          ElevatedButton.icon(
            onPressed: _cargarDatos,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5C6BC0),
                foregroundColor: Colors.white),
          ),
        ]),
      ),
    );
  }
}

class _DonaPainter extends CustomPainter {
  final double progreso;
  final Color colorRelleno;
  final Color colorFondo;

  _DonaPainter({
    required this.progreso,
    required this.colorRelleno,
    required this.colorFondo,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center  = Offset(size.width / 2, size.height / 2);
    final radius  = size.width / 2;
    const strokeW = 14.0;
    final rect    = Rect.fromCircle(center: center, radius: radius - strokeW / 2);

    canvas.drawArc(
      rect, -pi / 2, 2 * pi, false,
      Paint()
        ..color = colorFondo.withOpacity(0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );

    if (progreso > 0) {
      canvas.drawArc(
        rect, -pi / 2, 2 * pi * progreso, false,
        Paint()
          ..color = colorRelleno
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_DonaPainter old) => old.progreso != progreso;
}