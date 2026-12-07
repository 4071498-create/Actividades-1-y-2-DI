/// Órdenes que reconoce la app.
enum Comando { anadir, borrar, leer, ayuda, desconocido }

/// Elimina tildes y pasa a minúsculas para normalizar el texto.
String _normalizar(String texto) {
  const origen = 'áàäâéèëêíìïîóòöôúùüûñÁÀÄÂÉÈËÊÍÌÏÎÓÒÖÔÚÙÜÛÑ';
  const destino = 'aaaaeeeeiiiioooouuuunAAAAEEEEIIIIOOOOUUUUN';
  var resultado = texto.toLowerCase();
  for (var i = 0; i < origen.length; i++) {
    resultado = resultado.replaceAll(origen[i], destino[i]);
  }
  return resultado;
}

/// Interpreta el [texto] hablado y devuelve la [Comando] correspondiente.
///
/// No distingue mayúsculas ni tildes y reconoce sinónimos.
/// Si el texto está vacío o no coincide con ninguna orden, devuelve
/// [Comando.desconocido].
Comando interpretarComando(String texto) {
  if (texto.trim().isEmpty) return Comando.desconocido;

  final t = _normalizar(texto);

  const sinonimosAnadir = ['anadir', 'anade', 'nuevo', 'crear', 'add'];
  const sinonimoBorrar = ['borrar', 'borra', 'eliminar', 'quitar', 'delete'];
  const sinonimosLeer = ['leer', 'lee', 'cuantos', 'lista', 'list'];
  const sinonimosAyuda = ['ayuda', 'comandos', 'help'];

  for (final s in sinonimosAnadir) {
    if (t.contains(s)) return Comando.anadir;
  }
  for (final s in sinonimoBorrar) {
    if (t.contains(s)) return Comando.borrar;
  }
  for (final s in sinonimosLeer) {
    if (t.contains(s)) return Comando.leer;
  }
  for (final s in sinonimosAyuda) {
    if (t.contains(s)) return Comando.ayuda;
  }

  return Comando.desconocido;
}
