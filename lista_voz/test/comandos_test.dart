import 'package:flutter_test/flutter_test.dart';
import 'package:lista_voz/comandos.dart';

void main() {
  group('interpretarComando', () {
    // 1. Texto vacío → desconocido
    test('texto vacío devuelve desconocido', () {
      expect(interpretarComando(''), Comando.desconocido);
    });

    // 2. Texto sin orden conocida → desconocido
    test('texto sin orden devuelve desconocido', () {
      expect(interpretarComando('hola qué tal'), Comando.desconocido);
    });

    // 3. Sinónimos de añadir con tilde y mayúsculas
    test('«Añadir» (con tilde y mayúscula) devuelve anadir', () {
      expect(interpretarComando('Añadir'), Comando.anadir);
    });

    test('«anade» (sin tilde) devuelve anadir', () {
      expect(interpretarComando('anade'), Comando.anadir);
    });

    test('orden incrustada en frase devuelve anadir', () {
      expect(interpretarComando('por favor añade uno'), Comando.anadir);
    });

    // 4. Sinónimos de borrar
    test('«eliminar» devuelve borrar', () {
      expect(interpretarComando('eliminar'), Comando.borrar);
    });

    test('«quitar» devuelve borrar', () {
      expect(interpretarComando('quitar el último'), Comando.borrar);
    });

    // 5. Sinónimos de leer
    test('«cuántos» (con tilde) devuelve leer', () {
      expect(interpretarComando('cuántos elementos hay'), Comando.leer);
    });

    test('«lista» devuelve leer', () {
      expect(interpretarComando('lista'), Comando.leer);
    });

    // 6. Ayuda
    test('«comandos» devuelve ayuda', () {
      expect(interpretarComando('comandos'), Comando.ayuda);
    });

    test('«AYUDA» en mayúsculas devuelve ayuda', () {
      expect(interpretarComando('AYUDA'), Comando.ayuda);
    });
  });
}
