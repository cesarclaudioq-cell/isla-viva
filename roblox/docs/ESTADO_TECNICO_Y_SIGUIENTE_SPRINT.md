# ISLA VIVA — Estado técnico y siguiente sprint

**Rama:** `roblox-foundation-stabilization`  
**Versión de fuente:** `0.2.0-dev`  
**Estado:** base de scripts actualizada; falta ejecución y prueba en Roblox Studio.

## Correcciones realizadas en esta rama

1. **Inicio de expedición:** el reinicio del perfil ahora recibe el identificador de la partida y no lo borra al cambiar al estado Alive.
2. **Sincronización del HUD:** el servidor envía un estado inicial al entrar y publica actualizaciones periódicas, por lo que los indicadores ya no dependen de que el jugador toque un botón.
3. **Daño por supervivencia:** la vida ahora puede llegar a cero cuando hambre o hidratación alcanzan el nivel crítico; antes quedaba detenida en 1 y nunca entraba en Downed.
4. **Inventario:** retirar un objeto devuelve mensajes claros para errores y el consumo puede devolver el objeto a la mochila si el ítem no resulta utilizable.
5. **HUD móvil:** se agrega el indicador de temperatura y se conserva una interfaz compacta de supervivencia.

## Límites que siguen abiertos

- Todavía no hay mundo 3D terminado, mapa jurásico, modelos finales, dinosaurios animados ni efectos de calidad cinematográfica.
- No hay persistencia DataStore ni procesamiento real de compras.
- No existe aún una cola de matchmaking completa ni un ciclo de partida listo para producción.
- Las alianzas todavía no tienen flujo completo de invitación y aceptación.
- Las misiones actuales son definiciones de prototipo, no objetivos conectados a objetos reales del escenario.
- No se ha ejecutado Luau dentro de Roblox Studio; la verificación hecha hasta ahora confirma que los archivos quedaron guardados en GitHub, no que el juego compile o funcione en cliente.

## Orden de trabajo recomendado

### Sprint 2 — Datos y ciclo de partida
- Perfil persistente con guardado seguro y reintentos.
- Cola de expedición 8–12 jugadores y estados claros: lobby, preparación, activa, extracción y finalizada.
- Temporizador, reconexión y salida limpia de jugadores.
- Reglas de eliminación, objetos caídos y protección del inventario permanente.

### Sprint 3 — Interacciones jurásicas
- Sistema de interacción contextual para pistas, cofres, recursos y puertas.
- Objetivos de misión validados por el servidor.
- Primer comportamiento de fauna/dinosaurios con navegación, percepción y estados de alerta.
- Daño, derribo, rescate y extracción sin violencia gráfica.

### Sprint 4 — Mundo y calidad visual
- Bloqueo de composición de la estación temporal y la primera selva.
- Kit modular de rocas, árboles, ruinas, agua, campamento y señalética.
- Iluminación cinematográfica, niebla, audio ambiental y animaciones.
- Streaming por sectores, LOD y perfiles gráficos para móvil.
- Pruebas en Android de gama baja, media y alta, además de PC.

## Criterio de aceptación

No declarar una función terminada porque exista un archivo de código. Cada sistema debe probarse en Roblox Studio y en cliente; cada escena debe verse y jugarse bien en móvil. El tráiler es la referencia visual aspiracional: la primera entrega jugable debe conservar esa identidad, con optimización de calidad por dispositivo.