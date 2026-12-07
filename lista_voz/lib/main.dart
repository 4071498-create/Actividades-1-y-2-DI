import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'comandos.dart';

void main() {
  runApp(const ListaVozApp());
}

class ListaVozApp extends StatelessWidget {
  const ListaVozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista por voz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const PantallaLista(),
    );
  }
}

class PantallaLista extends StatefulWidget {
  const PantallaLista({super.key});

  @override
  State<PantallaLista> createState() => _PantallaListaState();
}

class _PantallaListaState extends State<PantallaLista> {
  // ── Voz ──────────────────────────────────────────────────────────────────
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _sttDisponible = false;
  bool _escuchando = false;
  String _transcripcion = '';
  String _ultimaOrden = '';

  // ── Lista ─────────────────────────────────────────────────────────────────
  final List<String> _elementos = [];

  // ── Ciclo de vida ─────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  Future<void> _inicializar() async {
    final disponible = await _stt.initialize(
      onError: (error) => debugPrint('STT error: $error'),
    );
    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.5);
    setState(() => _sttDisponible = disponible);
  }

  @override
  void dispose() {
    _stt.stop();
    _tts.stop();
    super.dispose();
  }

  // ── Reconocimiento ────────────────────────────────────────────────────────
  Future<void> _toggleEscucha() async {
    if (_escuchando) {
      await _stt.stop();
      setState(() => _escuchando = false);
      return;
    }

    setState(() {
      _escuchando = true;
      _transcripcion = '';
    });

    await _stt.listen(
      localeId: 'es_ES',
      listenFor: const Duration(seconds: 5),
      onResult: (result) {
        setState(() => _transcripcion = result.recognizedWords);
        if (result.finalResult) {
          setState(() => _escuchando = false);
          _procesarTexto(result.recognizedWords);
        }
      },
    );
  }

  void _procesarTexto(String texto) {
    final comando = interpretarComando(texto);
    setState(() => _ultimaOrden = _nombreComando(comando));

    switch (comando) {
      case Comando.anadir:
        _accionAnadir();
      case Comando.borrar:
        _accionBorrar();
      case Comando.leer:
        _accionLeer();
      case Comando.ayuda:
        _accionAyuda();
      case Comando.desconocido:
        _mostrarNoEntendido(texto);
    }
  }

  // ── Acciones ──────────────────────────────────────────────────────────────
  void _accionAnadir() {
    setState(() {
      _elementos.add('Elemento ${_elementos.length + 1}');
    });
    final msg = 'Añadido el elemento ${_elementos.length}';
    _hablar(msg);
  }

  void _accionBorrar() {
    if (_elementos.isEmpty) {
      _hablar('La lista está vacía');
      return;
    }
    setState(() => _elementos.removeLast());
    final msg = 'Borrado el elemento ${_elementos.length + 1}';
    _hablar(msg);
  }

  void _accionLeer() {
    final n = _elementos.length;
    final msg = n == 0 ? 'La lista está vacía' : 'Hay $n elemento${n == 1 ? '' : 's'}';
    _hablar(msg);
  }

  void _accionAyuda() {
    const msg =
        'Las órdenes disponibles son: añadir, borrar, leer y ayuda';
    _hablar(msg);
  }

  void _mostrarNoEntendido(String texto) {
    final snack = SnackBar(
      content: Text(
        texto.trim().isEmpty
            ? 'No he oído nada. Di «ayuda» para oír las órdenes.'
            : 'No he entendido «$texto». Di «ayuda» para oír las órdenes.',
      ),
      duration: const Duration(seconds: 4),
    );
    ScaffoldMessenger.of(context).showSnackBar(snack);
  }

  Future<void> _hablar(String texto) => _tts.speak(texto);

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _nombreComando(Comando c) => switch (c) {
        Comando.anadir => 'Añadir',
        Comando.borrar => 'Borrar',
        Comando.leer => 'Leer',
        Comando.ayuda => 'Ayuda',
        Comando.desconocido => 'Desconocido',
      };

  // ── UI ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista por voz'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          // Estado de la escucha
          _PanelEstado(
            escuchando: _escuchando,
            transcripcion: _transcripcion,
            ultimaOrden: _ultimaOrden,
          ),
          const Divider(height: 1),
          // Botones táctiles
          _BarraBotones(
            onAnadir: _accionAnadir,
            onBorrar: _accionBorrar,
            onLeer: _accionLeer,
          ),
          const Divider(height: 1),
          // Lista
          Expanded(
            child: _elementos.isEmpty
                ? const Center(child: Text('La lista está vacía'))
                : ListView.builder(
                    itemCount: _elementos.length,
                    itemBuilder: (_, i) => ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(_elementos[i]),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: Tooltip(
        message: _sttDisponible
            ? (_escuchando ? 'Detener escucha' : 'Pulsa para hablar')
            : 'Micrófono no disponible',
        child: FloatingActionButton(
          onPressed: _sttDisponible ? _toggleEscucha : null,
          backgroundColor: _escuchando
              ? colorScheme.error
              : _sttDisponible
                  ? colorScheme.primary
                  : colorScheme.surfaceContainerHighest,
          child: Icon(
            _escuchando ? Icons.mic : Icons.mic_none,
            color: _escuchando || _sttDisponible
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _PanelEstado extends StatelessWidget {
  const _PanelEstado({
    required this.escuchando,
    required this.transcripcion,
    required this.ultimaOrden,
  });

  final bool escuchando;
  final String transcripcion;
  final String ultimaOrden;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                escuchando ? Icons.hearing : Icons.hearing_disabled,
                color: escuchando ? Colors.red : Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                escuchando ? 'Escuchando…' : 'Micrófono en reposo',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: escuchando ? Colors.red : Colors.grey,
                ),
              ),
            ],
          ),
          if (transcripcion.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('🗣 $transcripcion', style: const TextStyle(fontSize: 15)),
          ],
          if (ultimaOrden.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Última orden: $ultimaOrden',
              style: const TextStyle(fontSize: 13, color: Colors.indigo),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarraBotones extends StatelessWidget {
  const _BarraBotones({
    required this.onAnadir,
    required this.onBorrar,
    required this.onLeer,
  });

  final VoidCallback onAnadir;
  final VoidCallback onBorrar;
  final VoidCallback onLeer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Tooltip(
            message: 'Añadir elemento',
            child: ElevatedButton.icon(
              onPressed: onAnadir,
              icon: const Icon(Icons.add),
              label: const Text('Añadir'),
            ),
          ),
          Tooltip(
            message: 'Borrar último elemento',
            child: ElevatedButton.icon(
              onPressed: onBorrar,
              icon: const Icon(Icons.delete),
              label: const Text('Borrar'),
            ),
          ),
          Tooltip(
            message: 'Leer número de elementos',
            child: ElevatedButton.icon(
              onPressed: onLeer,
              icon: const Icon(Icons.list),
              label: const Text('Leer'),
            ),
          ),
        ],
      ),
    );
  }
}
