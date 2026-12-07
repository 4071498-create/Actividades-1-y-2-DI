# lista_voz · Actividad 1 — Interfaces naturales

App Flutter que permite gestionar una lista de elementos mediante comandos de voz o botones táctiles.

## Cómo ejecutar

```bash
flutter pub get
flutter run
```

Para ejecutar las pruebas unitarias:

```bash
flutter test test/comandos_test.dart
```

## Órdenes de voz disponibles

| Orden | Sinónimos aceptados |
|-------|---------------------|
| Añadir | añadir, añade, nuevo, crear |
| Borrar | borrar, borra, eliminar, quitar |
| Leer | leer, lee, cuántos, lista |
| Ayuda | ayuda, comandos |

---

## Paso 5 · Reflexión

### 1. ¿El reconocimiento funciona en el dispositivo o en un servidor?

> **Rellena esta sección después de probarlo en modo avión.**

El reconocimiento de voz de Android con `speech_to_text` utiliza por defecto el motor de Google (`com.google.android.googlequicksearchbox`), que **envía el audio a servidores de Google** para procesarlo. Esto se puede comprobar activando el **modo avión**: si el reconocimiento deja de funcionar o tarda mucho más, confirma que necesita conexión.

Implicaciones:
- **Privacidad**: el audio sale del dispositivo y lo procesa un tercero. Para datos sensibles sería necesario un motor local como Vosk.
- **Coste**: consume datos móviles con cada escucha.
- **Latencia**: depende de la calidad de la conexión; en redes lentas la respuesta se nota retrasada.
- **Plataforma**: en iOS el comportamiento es similar con el motor de Apple; en escritorio (Linux/Windows/macOS) puede no haber ningún servicio disponible.

### 2. Dos situaciones en las que el usuario no podría usar la voz

1. **Lugar ruidoso** (calle, transporte público, evento): el micrófono capta demasiado ruido y el reconocedor no distingue las palabras.  
   → La app lo resuelve con los **botones táctiles** Añadir, Borrar y Leer, que hacen exactamente lo mismo que las órdenes de voz.

2. **Usuario con una limitación vocal** (afonía, mudez, dificultad del habla): no puede emitir órdenes claras que el reconocedor identifique.  
   → Igualmente, los **botones táctiles** garantizan el acceso completo a todas las funciones sin necesidad de usar el micrófono.
