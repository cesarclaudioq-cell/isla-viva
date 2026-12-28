# ISLA VIVA — Plan de pruebas y criterios de aceptación

**Versión de fuente:** 0.6.0-dev  
**Rama:** roblox-foundation-stabilization  
**Uso:** primera ejecución en Roblox Studio, antes de publicar o invitar testers.

Este documento separa las verificaciones automáticas de las pruebas que requieren Roblox Studio. No marcar una prueba como aprobada sin ejecutarla y revisar el resultado.

## A. Validación automática en GitHub

Workflow: `.github/workflows/roblox-source-validation.yml`

Debe completar:
- Construcción del place con Rojo a partir de `roblox/default.project.json`.
- Compilación sintáctica individual de cada archivo `.lua` dentro de `roblox/src` con `luau-compile`.
- Carga del place file como artefacto temporal de la ejecución.

Un resultado verde confirma mapeo del proyecto y sintaxis básica. No confirma ejecución de APIs de Roblox, comportamiento multijugador, guardado, colisiones ni rendimiento.

## B. Primera prueba individual en Studio

Usar una copia de prueba sin publicar. Si DataStore no está habilitado, se puede probar el recorrido sin persistencia.

1. Abrir el place file generado por Rojo y pulsar **Play**.
   - Esperado: el servidor no muestra errores rojos en Output y aparece la isla jurásica.
2. Aparecer en la Estación del Tiempo.
   - Esperado: el personaje queda sobre la plataforma y se ve el HUD.
3. Esperar a que cargue el perfil y acercarse a la consola.
   - Esperado: se puede iniciar la expedición en Studio con un solo cliente.
4. Ir al manantial y recoger agua.
   - Esperado: aparece el botón táctil **USAR AGUA** con la cantidad correcta.
5. Usar el agua.
   - Esperado: la hidratación aumenta y el contador de botellas disminuye.
6. Recoger la llave antigua en las ruinas y abrir el cofre.
   - Esperado: la llave se consume, aparece la reliquia en el inventario y el objetivo cambia a extracción.
7. Llegar al portal con la reliquia y extraer.
   - Esperado: el estado cambia a Extracted, se vuelve a la estación y se otorgan una sola vez 60 pétalos y 40 XP.
8. Revisar HUD.
   - Esperado: se actualizan pétalos, XP, barras de supervivencia y objetivo.

## C. Temperatura y supervivencia

1. Observar el cambio suave de iluminación durante la sesión.
   - Esperado: ClockTime avanza con el reloj simulado.
2. Permanecer en zona baja al mediodía simulado.
   - Esperado: el índice térmico puede entrar en zona de calor y aumentar consumo de hidratación/energía.
3. Acercarse al río o entrar en una zona de refugio.
   - Esperado: la temperatura objetivo baja y el índice deja de subir tan rápido.
4. Subir a las cumbres.
   - Esperado: el enfriamiento por altura puede llevar el índice a zona fría.
5. Revisar el HUD.
   - Esperado: los avisos de CALOR, FRÍO y PELIGRO aparecen según los umbrales configurados.

Los valores son de balance preliminar; se deben ajustar después de jugar una ronda completa.

## D. Multijugador, alianzas y rescate

1. En Studio, abrir **Test → Server & Clients**, seleccionar dos clientes.
2. Cambiar temporalmente `MinPlayers = 8` a `MinPlayers = 2` en `Config.lua` solo para esta prueba local.
3. Entrar con ambos clientes y comenzar la ronda.
   - Esperado: ambos aparecen en la misma expedición.
4. Un jugador crea una alianza e invita al otro.
   - Esperado: la invitación aparece únicamente en el jugador objetivo.
5. El segundo jugador acepta y luego uno rompe la alianza.
   - Esperado: el HUD refleja el vínculo y su separación.
6. Forzar el estado derribado mediante una herramienta de prueba temporal de Studio o daño controlado del servidor.
   - Esperado: el jugador queda inmovilizado, aparece el prompt de ayuda y otro participante puede revivirlo manteniendo la interacción 3 segundos.
7. Dejar vencer los 45 segundos en una prueba controlada.
   - Esperado: el jugador queda eliminado, vuelve a la estación y una parte del inventario de expedición aparece como botín físico recuperable por un compañero de esa misma ronda.
8. Restaurar obligatoriamente `MinPlayers = 8`.

La IA de dinosaurios no puede probarse hasta importar un NPC riggeado con Humanoid y HumanoidRootPart, añadir animaciones y etiquetarlo `IslaVivaDinosaur`.

## E. Perfil persistente — solo experiencia privada de prueba

**Nunca habilitar acceso de Studio a los DataStores de producción.**

1. Crear una experiencia de prueba privada separada.
2. Publicar solo esa copia privada y activar **Enable Studio Access to API Services** en sus opciones de seguridad.
3. Entrar, completar una extracción y anotar los valores de pétalos y XP.
4. Salir normalmente y volver a entrar.
   - Esperado: los saldos continúan.
5. Revisar Output para mensajes de carga y guardado.
6. Simular dos sesiones con el mismo usuario solo en condiciones controladas.
   - Esperado: el bloqueo de sesión evita que dos servidores modifiquen simultáneamente el mismo perfil.
7. Cerrar la sesión/servidor y verificar que el bloqueo se libere.

El perfil versión 1 guarda Petals, XP, derechos permanentes y el último ID de partida recompensada. El inventario temporal de una ronda no se persiste.

## F. Seguridad básica

- Intentar anotarse a la expedición con una solicitud remota desde lejos de la consola.
  - Esperado: el servidor rechaza la solicitud por distancia.
- Intentar recoger agua, obtener la llave, abrir el cofre o usar consumibles sin pertenecer a una partida activa.
  - Esperado: el servidor rechaza la acción aunque el cliente intente invocar el remoto o activar un prompt.
- Comprobar que los dinosaurios solo detecten participantes vivos de la expedición jurásica activa.
  - Esperado: ignoran jugadores en la estación, jugadores de otra era, participantes resueltos y jugadores protegidos al reaparecer.
- Intentar invitar a alguien que no pertenece a la misma expedición, que está fuera de rango o que no está activo.
  - Esperado: el servidor rechaza la invitación.
- Enviar IDs de objetos desconocidos o cantidades fuera de rango al inventario.
  - Esperado: el servidor rechaza el cambio.
- Repetir la interacción del portal tras una extracción confirmada.
  - Esperado: no se vuelve a resolver la partida ni se repite la recompensa.

## G. Revisión visual y de rendimiento

- Capturar una imagen general de la isla, estación, campamento, ruinas y portal.
- Revisar terreno, puntos de spawn, prompts, puentes, colisiones y caída fuera del mapa.
- Probar el HUD en pantalla angosta y con controles táctiles.
- Probar en un Android real y revisar caída de FPS, tiempos de carga, memoria y temperatura del dispositivo.
- Reemplazar el blockout con assets hero solo después de que el recorrido jugable esté estable.

## H. Reglas para declarar una prueba aprobada

Una prueba se considera aprobada solo cuando:
- Se ejecutó en Studio o dispositivo real, según corresponda.
- Se revisó Output y no quedan errores relevantes.
- El resultado esperado se observó dos veces seguidas.
- Se guardó captura, video o registro que permita reproducir el resultado.

No publicar ni habilitar servidores abiertos hasta completar los bloques B, D, E y G, y corregir las fallas descubiertas.
