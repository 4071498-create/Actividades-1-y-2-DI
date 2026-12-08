# notas_gestos - Actividad 2: Agitar para deshacer

App Flutter de notas donde agitar el movil recupera la ultima nota borrada.

## Como ejecutar

```bash
flutter pub get
flutter run
```

Para ejecutar las pruebas unitarias:

```bash
flutter test test/detector_agitado_test.dart
```

## Funcionalidades

- Anadir notas escribiendo en el campo de texto
- Borrar notas deslizando hacia la izquierda o con el boton de papelera
- Agitar el movil para recuperar la ultima nota borrada
- Boton "Deshacer" en el SnackBar como alternativa tactil al gesto (WCAG 2.5.4)
- Interruptor para activar/desactivar el gesto de agitar
- Icono en la AppBar que indica si el gesto esta activo

---

## Paso 5 - Reflexion

### 1. Umbral elegido y por que

> Rellena aqui despues de probar los tres umbrales caminando con el movil.
>
> Ejemplo: "Con 10 m/s2 se activa con cualquier movimiento brusco al caminar.
> Con 25 m/s2 hay que agitar con mucha fuerza. El umbral de 15 m/s2 es el
> mas equilibrado: no se activa al caminar normal pero si con una sacudida
> clara e intencionada."

### 2. Por que userAccelerometerEventStream y no accelerometerEventStream

`accelerometerEventStream` incluye la gravedad terrestre (9.8 m/s2 siempre
presente en el eje vertical), lo que provoca que el modulo en reposo ya sea
cercano a 9.8 m/s2. Esto hace que sea muy dificil distinguir una sacudida
real de la gravedad estatica.

`userAccelerometerEventStream` descuenta la gravedad, por lo que en reposo
el modulo es cercano a 0. Solo detecta aceleracion debida al movimiento del
usuario, lo que hace el umbral mucho mas preciso y predecible.

### 3. Dos condiciones de WCAG 2.5.4 que cumple la app

WCAG 2.5.4 (Activacion mediante movimiento) exige que:

1. **Toda funcion activada por movimiento tenga una alternativa de interfaz**:
   la app cumple esto con el boton "Deshacer" del SnackBar, que hace
   exactamente lo mismo que agitar el movil.

2. **El usuario pueda desactivar la respuesta al movimiento** para evitar
   activaciones accidentales: la app cumple esto con el SwitchListTile
   "Agitar para deshacer", que desactiva completamente la escucha del sensor.
