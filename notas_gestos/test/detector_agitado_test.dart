import 'package:flutter_test/flutter_test.dart';
import 'package:notas_gestos/detector_agitado.dart';

void main() {
  group('DetectorAgitado', () {
    final t0 = DateTime(2026, 1, 1, 12, 0, 0);

    // 1. Reposo: modulo bajo -> false
    test('reposo no detecta sacudida', () {
      final d = DetectorAgitado();
      expect(d.procesar(0, 0, 0, t0), isFalse);
    });

    // 2. Sacudida clara: modulo > umbral -> true
    test('sacudida fuerte devuelve true', () {
      final d = DetectorAgitado();
      expect(d.procesar(10, 10, 10, t0), isTrue);
    });

    // 3. Segunda sacudida dentro de la pausa -> false
    test('segunda sacudida dentro de la pausa se ignora', () {
      final d = DetectorAgitado();
      d.procesar(10, 10, 10, t0);
      final dentroDePausa = t0.add(const Duration(milliseconds: 500));
      expect(d.procesar(10, 10, 10, dentroDePausa), isFalse);
    });

    // 4. Sacudida pasada la pausa -> true de nuevo
    test('sacudida pasada la pausa se detecta de nuevo', () {
      final d = DetectorAgitado();
      d.procesar(10, 10, 10, t0);
      final trasPausa = t0.add(const Duration(seconds: 2));
      expect(d.procesar(10, 10, 10, trasPausa), isTrue);
    });
  });
}
