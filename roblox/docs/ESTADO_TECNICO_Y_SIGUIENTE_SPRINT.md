# ISLA VIVA — Estado técnico y siguiente sprint

**Rama:** roblox-foundation-stabilization  
**Versión de fuente:** 0.6.0-dev  
**Estado:** sistemas de expedición, rescate, botín, perfil persistente y temperatura jurásica guardados en GitHub. Falta la primera ejecución en Roblox Studio.

## Trabajo realizado

### Base técnica
- El estado de supervivencia y el inventario de expedición son autoritativos en el servidor.
- El servidor publica vida, hidratación, comida, energía, temperatura, estado, alianza y objetivo al HUD.
- El perfil persistente guarda Petals, XP, derechos permanentes y el último ID de partida recompensada; el inventario temporal de la ronda no se guarda.
- La extracción confirmada por el servidor entrega 60 pétalos y 40 XP. La misma partida no puede volver a otorgar esa recompensa y el HUD muestra ambos saldos.
- El servidor comprueba la distancia física a la consola antes de aceptar la inscripción remota; el cliente ya no puede marcar misiones de prueba como completadas.
- Las interacciones de expedición y el uso de consumibles verifican en el servidor que el jugador siga vivo, pertenezca a la partida activa y no tenga un resultado ya resuelto.
- La IA de dinosaurios solo puede perseguir participantes vivos de una partida jurásica activa; ignora jugadores de la estación, de otras eras o ya resueltos.
- El perfil usa DataStore `IslaVivaPlayerData_v1`, esquema 1, `UpdateAsync`, reintentos, bloqueo de sesión por servidor, autosave cada 60 segundos y guardado al salir/cerrar.
- Si el DataStore no está habilitado en Studio, se permite probar en modo local sin guardar. En servidor publicado, si no se puede verificar el perfil, se bloquea el inicio de la expedición para no jugar con progreso permanente sin cargar.
- El HUD muestra un índice térmico de 0 a 100, no grados Celsius. La temperatura jurásica cambia durante un ciclo de día simulado. El calor aumenta el consumo de agua y energía; el río y las zonas de refugio reducen la exposición. Los umbrales extremos quedan configurables para otras eras.
- El daño por hambre/sed, calor extremo y ataques de dinosaurio usa una única barra de vida autoritativa y puede provocar el estado derribado.
- Un compañero de la misma expedición puede reanimar al jugador derribado con una interacción de mantener presionado; tiene 45 segundos para ayudarlo.
- Si no lo reaniman, queda eliminado, se restaura su movimiento, vuelve a la estación y suelta parte del inventario como botín físico recuperable.
- Cuando se agota el tiempo, el botín recibe el mismo tratamiento que una eliminación. La caída del inventario es idempotente para evitar soltarlo dos veces.
- La cantidad de botín usa el porcentaje configurado con redondeo hacia abajo; las pilas pequeñas pueden no soltar unidades.
- Los derechos permanentes están separados del inventario temporal y no se eliminan al perder una ronda.
- La partida publicada exige un mínimo de 8 participantes y admite hasta 12; Studio permite iniciar en solitario para pruebas iniciales.

### Primera expedición jurásica
- Generador de terreno con isla, lomas rocosas, río y puente.
- Estación del Tiempo con consola para anotarse.
- Campamento rival, fogón, cajas y dos zonas de refugio detectables.
- Ruinas con estela, llave antigua y cofre.
- Manantial para recoger agua.
- Portal de extracción.
- Árboles, rocas, iluminación, atmósfera y corrección de color.
- Interacciones del servidor para encontrar llave, abrir cofre, obtener reliquia y extraerla.
- Las interacciones usan ProximityPrompt, compatible con teclado, gamepad y controles táctiles.

### Persistencia
- Los perfiles almacenan Petals, XP, PermanentEntitlements y LastRewardedMatchId.
- Se utiliza un identificador de sesión del servidor con vencimiento de bloqueo para reducir la posibilidad de que dos servidores sobrescriban el mismo perfil a la vez.
- Los datos se guardan al salir y al cerrar el servidor; el autosave corre cada 60 segundos.
- No hay todavía un sistema final de recompensas, economía, compras ni recibos de Marketplace. Los campos persistentes son la base para esas funciones.

## Recorrido previsto para la primera prueba

1. El jugador aparece en la Estación del Tiempo.
2. Espera a que termine la carga del perfil; luego se acerca a la consola.
3. En Studio la expedición arranca con un solo jugador; publicada requiere 8 participantes.
4. El jugador explora la selva, recoge agua y puede aliviar el calor cerca del río o dentro de los refugios.
5. Llega a las ruinas, recoge la llave y abre el cofre.
6. Lleva la reliquia al portal de extracción.
7. Si el jugador queda derribado, otro participante puede reanimarlo; si no, se elimina y suelta botín.

## Validación automática agregada

- El repositorio ahora tiene un workflow de GitHub Actions para compilar el place con Rojo y pasar todos los scripts Luau por el compilador oficial.
- El workflow genera un artefacto temporal de la place para descargar desde la ejecución de Actions.
- Esa automatización detecta problemas de estructura del proyecto y sintaxis de Luau, pero no reemplaza Roblox Studio: no simula DataStores, NPCs, teletransportes, red, controles móviles, iluminación ni rendimiento.
- La ejecución más reciente de CI se disparó tras estos cambios y quedó en cola; todavía no hay un resultado verde verificado.

## Qué falta antes de llamarlo jugable y aprobado

- Abrir el proyecto en Roblox Studio y resolver cualquier error de Luau o de API que aparezca.
- Verificar que el perfil carga, guarda y libera el bloqueo en una experiencia de prueba separada.
- Probar la primera expedición con teclado y controles táctiles.
- Ejecutar el modo de prueba con varios clientes; la opción de inicio individual solo está pensada para una sesión Studio con un cliente.
- Comprobar el cierre de ronda cuando todos extraen, quedan eliminados, se desconectan o se agota el temporizador.
- Verificar posiciones de spawn, terreno, prompts, temperatura, refugios, teletransportes y el flujo completo.
- Probar invitaciones/aceptación/ruptura de alianzas con varios clientes; completar intercambio seguro y recompensas.
- Configurar el máximo de jugadores del servidor en Roblox Studio/Creator Dashboard en consonancia con el límite de 12.
- Importar dinosaurios con modelos y rig, etiquetarlos IslaVivaDinosaur, añadir animaciones/sonidos y probar navegación y comportamiento del módulo de IA.
- Reemplazar el blockout procedural por assets 3D finales y realizar el pase visual cinematográfico.
- Optimizar y probar en teléfonos Android reales y PC.

## Estándar visual y honestidad de estado

El tráiler conceptual define la dirección artística aspiracional. El mapa actual es un blockout procedural que permite comprobar escala, recorrido y puntos de misión; no tiene todavía la calidad final de personajes, dinosaurios, vegetación y arquitectura. La escena final deberá mantener la identidad visual del tráiler y escalar efectos/detalle según el dispositivo.

La escritura en GitHub confirma que el código está guardado, no que haya compilado o funcionado en Studio. No se debe publicar ni distribuir esta rama como juego terminado sin pruebas.

## Próximo paso en Windows

1. Descargar la rama `roblox-foundation-stabilization` y abrir la carpeta `roblox`.
2. Instalar Roblox Studio y Rojo, construir el archivo con `rojo.exe build` y sincronizar con `rojo.exe serve`.
3. Abrir el proyecto en una experiencia de prueba sin publicar y revisar `View → Output`.
4. Para verificar DataStore, usar una experiencia de prueba separada y activar **Enable Studio Access to API Services** solamente allí. No habilitarlo contra el universo de producción: Studio puede acceder al mismo almacén de datos y sobrescribir datos reales.
5. Probar primero con un cliente, después con dos clientes para alianzas y rescates.
6. Corregir los errores de ejecución y recién entonces avanzar al arte hero y dinosaurios.

Referencias oficiales:
- Roblox Data Stores: https://create.roblox.com/docs/cloud-services/data-stores
- Roblox Studio testing modes: https://create.roblox.com/docs/studio/testing-modes
- Roblox Studio setup: https://create.roblox.com/docs/studio/setup
