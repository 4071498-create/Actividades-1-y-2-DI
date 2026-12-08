import 'dart:math';

/// Detecta si la aceleración lineal supera un umbral,
/// ignorando lecturas durante una pausa tras cada sacudida.
class DetectorAgitado {
  /// Aceleración mínima en m/s² para considerar una sacudida.
  final double umbral;

  /// Tiempo mínimo entre sacudidas consecutivas.
  final Duration pausa;

  DateTime? _ultimaSacudida;

  DetectorAgitado({
    this.umbral = 15.0,
    this.pausa = const Duration(seconds: 1),
  });

  /// Procesa una lectura del acelerómetro.
  ///
  /// Devuelve [true] si se detecta una sacudida nueva (módulo > umbral
  /// y ha pasado la pausa desde la última).
  /// [instante] se recibe como parámetro para facilitar las pruebas.
  bool procesar(double x, double y, double z, DateTime instante) {
    final modulo = sqrt(x * x + y * y + z * z);

    if (modulo < umbral) return false;

    // Dentro de la pausa → ignorar
    if (_ultimaSacudida != null &&
        instante.difference(_ultimaSacudida!) < pausa) {
      return false;
    }

    _ultimaSacudida = instante;
    return true;
  }
}
