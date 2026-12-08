Actividad 1:
  Pregunta 1: 
  El reconocimiento de mi dispositivo funciona de manera local ya que la aplicación funciona perfectamente en modo avión. 
  En cuanto a los criterios: 
  - Según la privacidad, el audio no sale del móvil por lo que no hay riesgos de que sea procesado por un tercero. 
  - No hay coste ya que al funcionar de manera local no consume datos móviles.
  - La latencia, al no depender de la red la respuesta es prácticamente instantánea.
  - Plataforma, funciona según el motos offline de google disponible en Android moderno, en iOS o escritorio puede no estar disponible.
  
  Pregunta 2:
  Dos situaciones donde no se pueda usar la voz pueden ser en un lugar con mucho ruido de ambiente o un usuario con limitación vocal como puede ser una dificultad del habla.
  Mi aplicación resuelve este problema implementando unos botones táctiles para realizar cada acción que se pueda hacer por voz.



Actividad 2:
  Pregunta 1:
  He escogido 15 m/s2 por que con 10 detectaba la sacudida con casi cualquier movimiento y con 25 había que agitar con demasiada fuerza para que lo reconociera.

  Pregunta 2:
  accelerometerEventStream incluye la gravedad terrestre en el umbral por lo que aun estando en reposo se podría disparar el umbral, mientras que userAccelerometerEventStream descuenta la gravedad y solo mide la aceleración debida al movimiento del usuario.

  Pregunta 3:
  - 1: Toda función activada por movimiento tenga una alternativa de interfaz: la app cumple esto con el botón "Deshacer", sin necesidad de agitar el movil.
  - 2: El usuario pueda desactivar la respuesta al movimiento para evitar activaciones accidentales: la app cumple esto con el interruptor "Agitar para deshacer", que desactiva completamente la escucha del acelerómetro.
