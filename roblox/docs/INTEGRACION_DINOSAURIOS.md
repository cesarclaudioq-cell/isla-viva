# Integración de dinosaurios — ISLA VIVA

## Qué está preparado

El módulo `DinosaurAIService.lua` trabaja del lado del servidor con NPCs de Roblox que tengan:
- Un Model.
- Un Humanoid vivo.
- Una pieza BasePart llamada `HumanoidRootPart`.
- La etiqueta de CollectionService `IslaVivaDinosaur`.

Al etiquetar un modelo válido, el servicio lo registra automáticamente.

## Comportamiento programado

- Patrulla dentro de un radio alrededor del punto donde aparece.
- Busca participantes activos dentro del rango de detección.
- Solo considera jugadores vivos de la partida jurásica activa y descarta participantes que ya resolvieron su resultado.
- Ignora jugadores que todavía estén protegidos en el spawn.
- Persigue al objetivo usando PathfindingService y puntos de ruta.
- Ataca al estar cerca, con daño configurable y tiempo de espera entre ataques.
- Aplica el daño al sistema de vida del servidor compartido con hambre/sed; al llegar a cero, el jugador queda derribado y puede ser reanimado.
- Escribe el estado actual en el atributo `DinosaurState`: Patrolling, Hunting, Attacking o Inactive.
- Reproduce opcionalmente un sonido llamado `DinoRoar` si se encuentra dentro del modelo.

## Parámetros configurables

En `ReplicatedStorage/Shared/Config.lua`:
- AcquisitionRange: distancia de adquisición.
- AttackRange: distancia de ataque.
- Damage: daño por ataque.
- AttackCooldown: pausa entre ataques.
- WalkSpeed y ChaseSpeed.
- PatrolRadius y ThinkSeconds.

## Integración pendiente

Este módulo no crea ni importa un modelo de dinosaurio. Falta seleccionar/crear un modelo 3D con rig y animaciones, revisar sus colisiones y escala, añadir sonido, etiquetarlo con `IslaVivaDinosaur` desde Studio y probar su navegación en el terreno real.

La primera criatura recomendada es un velociraptor explorador de tamaño mediano. Más adelante se podrán agregar especies distintas con atributos de velocidad, radio de detección y daño. No presentar este módulo como un dinosaurio final ya visible ni como IA aprobada antes de probarlo en Studio.
