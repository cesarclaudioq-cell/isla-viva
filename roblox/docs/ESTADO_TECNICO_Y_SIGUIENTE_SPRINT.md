# ISLA VIVA — Estado técnico y siguiente sprint

**Rama:** roblox-foundation-stabilization  
**Versión de fuente:** 0.5.0-dev  
**Estado:** generador de escenario y flujo de primera expedición guardados en GitHub; falta la primera ejecución en Roblox Studio.

## Trabajo realizado

### Base técnica
- El reinicio de expedición conserva el identificador de la partida.
- El servidor publica el estado de supervivencia al entrar y de forma periódica.
- El HUD muestra vida, agua, comida, energía, el valor provisional de temperatura y el objetivo actual.
- La temperatura todavía es un valor de prueba; falta conectarla con clima, biomas, refugios y efectos de supervivencia.
- El daño por hambre/sed y los ataques de dinosaurio usan una única barra de vida autoritativa del servidor y pueden provocar el estado derribado.
- Un compañero de la misma expedición puede reanimar al jugador derribado con una interacción de mantener presionado; tiene 45 segundos para ayudarlo.
- Si no lo reaniman, queda eliminado, se restaura su movimiento, vuelve a la estación y suelta parte del inventario de expedición como botín físico recuperable por participantes de esa ronda.
- El inventario valida cantidades y separa objetos de expedición de derechos permanentes.
- La partida publicada exige un mínimo de 8 participantes y admite hasta 12; Studio permite iniciar en solitario para pruebas iniciales.

### Primera expedición jurásica
- Generador de terreno con isla, lomas rocosas, río y puente.
- Estación del Tiempo con consola para anotarse.
- Campamento rival, fogón, refugios y cajas.
- Ruinas con estela, llave antigua y cofre del tesoro.
- Manantial para recoger agua.
- Portal de extracción.
- Árboles, rocas, iluminación, atmósfera y corrección de color.
- Interacciones del servidor para encontrar llave, abrir cofre, obtener reliquia y extraerla.
- Las interacciones usan ProximityPrompt, compatible con teclado, gamepad y controles táctiles en dispositivos móviles.

## Recorrido previsto para la primera prueba

1. El jugador aparece en la Estación del Tiempo.
2. Se acerca a la consola y elige iniciar la expedición.
3. En Studio la expedición arranca con un solo jugador; publicada requiere 8 participantes.
4. El jugador explora la selva, recoge agua y llega a las ruinas.
5. Examina la estela, recoge la llave y abre el cofre.
6. Lleva la reliquia al portal de extracción.

## Qué falta antes de llamarlo jugable y aprobado

- Abrir el proyecto en Roblox Studio y resolver cualquier error de Luau o de API que aparezca.
- Probar las interacciones con teclado y controles táctiles.
- Ejecutar el modo de prueba con varios clientes; la opción de inicio individual solo está pensada para una sesión Studio con un cliente.
- Comprobar que la ronda se cierra cuando todos extraen, quedan eliminados, se desconectan o se agota el temporizador.
- Verificar posiciones de spawn, terreno, prompts, teletransportes y el flujo completo hasta la extracción.
- Añadir guardado persistente y probar reanimación/botín físico; el temporizador y el cierre básico de ronda ya están programados.
- Implementar temperatura ambiental según bioma/clima, protección por refugio y consecuencias jugables.
- Probar invitaciones/aceptación/ruptura de alianzas con varios clientes; completar intercambio seguro, persistencia de inventario y compras.
- Configurar el máximo de jugadores del servidor en Roblox Studio/Creator Dashboard en consonancia con el límite de 12; el script no cambia ese ajuste del lugar.
- Importar dinosaurios con modelos y rig, etiquetarlos IslaVivaDinosaur, añadir animaciones/sonidos y probar navegación y comportamiento del módulo de IA.
- Reemplazar el blockout procedural por assets 3D finales y realizar el pase visual cinematográfico.
- Optimizar y probar en teléfonos Android reales y PC.

## Estándar visual y honestidad de estado

El tráiler conceptual define la dirección artística aspiracional. El mapa actual es un blockout procedural que permite comprobar escala, recorrido y puntos de misión; no tiene todavía la calidad final de personajes, dinosaurios, vegetación y arquitectura. La escena final deberá mantener la identidad visual del tráiler y escalar efectos/detalle según el dispositivo.

La escritura en GitHub confirma que el código está guardado, no que haya compilado o funcionado en Studio. No se debe publicar ni distribuir esta rama como juego terminado sin pruebas.

## Próximo paso en Windows

1. Instalar Roblox Studio desde el sitio oficial.
2. Instalar Rojo y el plugin oficial/compatible de Rojo.
3. Sincronizar la carpeta roblox usando default.project.json.
4. Abrir una experiencia vacía de prueba, iniciar Play y revisar Output.
5. Corregir errores, probar el recorrido entero y recién entonces avanzar al arte hero y dinosaurios.