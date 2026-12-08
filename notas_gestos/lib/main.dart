import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'detector_agitado.dart';

void main() {
  runApp(const NotasGestosApp());
}

class NotasGestosApp extends StatelessWidget {
  const NotasGestosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas con gestos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PantallaNotas(),
    );
  }
}

class _NotaBorrada {
  final String texto;
  final int indice;
  _NotaBorrada(this.texto, this.indice);
}

class PantallaNotas extends StatefulWidget {
  const PantallaNotas({super.key});

  @override
  State<PantallaNotas> createState() => _PantallaNotasState();
}

class _PantallaNotasState extends State<PantallaNotas> {
  // Lista de notas
  final List<String> _notas = [];
  _NotaBorrada? _ultimaBorrada;

  // Campo de texto
  final TextEditingController _ctrl = TextEditingController();

  // Sensor
  final DetectorAgitado _detector = DetectorAgitado();
  StreamSubscription<UserAccelerometerEvent>? _suscripcion;
  bool _gestureActivo = true;
  bool _sensorDisponible = true;

  @override
  void initState() {
    super.initState();
    _suscribirSensor();
  }

  void _suscribirSensor() {
    if (!_gestureActivo) return;
    try {
      _suscripcion = userAccelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(
        (event) {
          final detectado = _detector.procesar(
            event.x, event.y, event.z,
            DateTime.now(),
          );
          if (detectado && _ultimaBorrada != null) {
            _restaurarNota();
          }
        },
        onError: (_) {
          setState(() => _sensorDisponible = false);
          _mostrarSnack('Este dispositivo no tiene acelerometro');
          if (mounted) setState(() => _gestureActivo = false);
        },
      );
    } catch (_) {
      setState(() {
        _sensorDisponible = false;
        _gestureActivo = false;
      });
    }
  }

  void _cancelarSuscripcion() {
    _suscripcion?.cancel();
    _suscripcion = null;
  }

  @override
  void dispose() {
    _cancelarSuscripcion();
    _ctrl.dispose();
    super.dispose();
  }

  // Acciones
  void _anadirNota() {
    final texto = _ctrl.text.trim();
    if (texto.isEmpty) return;
    setState(() => _notas.add(texto));
    _ctrl.clear();
  }

  void _borrarNota(int indice) {
    final texto = _notas[indice];
    setState(() {
      _ultimaBorrada = _NotaBorrada(texto, indice);
      _notas.removeAt(indice);
    });
    _mostrarSnackDeshacer();
  }

  void _restaurarNota() {
    if (_ultimaBorrada == null) return;
    final nb = _ultimaBorrada!;
    setState(() {
      final pos = nb.indice.clamp(0, _notas.length);
      _notas.insert(pos, nb.texto);
      _ultimaBorrada = null;
    });
    _mostrarSnack('Nota recuperada al agitar');
  }

  void _mostrarSnackDeshacer() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Nota borrada'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: _restaurarNota,
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _mostrarSnack(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primaryContainer,
        title: const Text('Notas'),
        actions: [
          Tooltip(
            message: _gestureActivo
                ? 'Agitar para deshacer: activo'
                : 'Agitar para deshacer: inactivo',
            child: Icon(
              _gestureActivo ? Icons.vibration : Icons.do_not_disturb,
              color: _gestureActivo ? colorScheme.primary : Colors.grey,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          // Interruptor de gesto
          SwitchListTile(
            title: const Text('Agitar para deshacer'),
            value: _gestureActivo,
            onChanged: _sensorDisponible
                ? (val) {
                    setState(() => _gestureActivo = val);
                    if (val) {
                      _suscribirSensor();
                    } else {
                      _cancelarSuscripcion();
                    }
                  }
                : null,
          ),
          const Divider(height: 1),
          // Campo de nueva nota
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(
                      hintText: 'Nueva nota...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _anadirNota(),
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Anadir nota',
                  child: IconButton.filled(
                    icon: const Icon(Icons.add),
                    onPressed: _anadirNota,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Lista de notas
          Expanded(
            child: _notas.isEmpty
                ? const Center(child: Text('No hay notas'))
                : ListView.builder(
                    itemCount: _notas.length,
                    itemBuilder: (ctx, i) => Dismissible(
                      key: ValueKey('${_notas[i]}_$i'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _borrarNota(i),
                      child: ListTile(
                        title: Text(_notas[i]),
                        trailing: Tooltip(
                          message: 'Borrar nota',
                          child: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _borrarNota(i),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
