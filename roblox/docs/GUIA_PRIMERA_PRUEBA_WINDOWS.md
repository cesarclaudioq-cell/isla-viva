# Guía de instalación y primera prueba — Windows

Esta guía prepara el entorno local para probar la rama de desarrollo de ISLA VIVA. No publiques la experiencia todavía.

## 1. Instalar Roblox Studio

Descargalo desde el sitio oficial y abrilo con tu cuenta de Roblox:

https://create.roblox.com/docs/studio/setup

## 2. Descargar el código de ISLA VIVA

Descargá el ZIP de esta rama:

https://github.com/cesarclaudioq-cell/isla-viva/archive/refs/heads/roblox-foundation-stabilization.zip

Extraelo en una carpeta fácil de encontrar. Dentro, abrí la carpeta **roblox**. Allí debe estar el archivo **default.project.json**.

## 3. Instalar Rojo para Windows

Rojo conecta los archivos Luau del proyecto con Roblox Studio. Tiene dos piezas: el programa de línea de comandos y el plugin de Studio.

- Guía oficial de instalación: https://rojo.space/docs/installation/
- Versiones oficiales para descargar: https://github.com/rojo-rbx/rojo/releases

Descargá el ejecutable de Windows de una versión estable de Rojo 7. Guardá el ejecutable en una carpeta conocida.

## 4. Instalar el plugin Rojo en Studio

Abrí una consola de Windows (CMD), navegá hasta la carpeta donde guardaste rojo.exe y ejecutá:

    rojo.exe plugin install

También podés instalar el plugin desde la página oficial de Rojo/Creator Store, siguiendo la guía oficial.

## 5. Construir el archivo de prueba

Abrí CMD directamente dentro de la carpeta **roblox** que contiene default.project.json. Ejecutá:

    rojo.exe build -o IslaViva-Jurasico-Prueba.rbxlx

El comando debe crear el archivo IslaViva-Jurasico-Prueba.rbxlx. Si aparece un error, guardá el texto exacto; no continúes a ciegas.

## 6. Abrir y sincronizar en Studio

1. Abrí IslaViva-Jurasico-Prueba.rbxlx en Roblox Studio.
2. Abrí la pestaña Plugins y el plugin Rojo.
3. Iniciá el servidor de sincronización desde CMD, en esa misma carpeta:

       rojo.exe serve default.project.json

4. En el plugin Rojo de Studio, conectate al servidor local.
5. En Studio, usá **Play** para iniciar la simulación.

Al comenzar el servidor, el script genera el primer escenario jurásico y coloca al jugador en la Estación del Tiempo. Acercate a la consola y activá el aviso de interacción para entrar en la expedición.

## 7. Recorrido de prueba

- Consola de la Estación del Tiempo: iniciar expedición.
- Manantial: llenar una botella.
- Estela de las ruinas: recoger la llave antigua.
- Cofre: abrirlo con la llave.
- Portal de extracción: entregar/asegurar la reliquia y terminar el recorrido.

En una prueba individual de Studio se habilita el inicio en solitario. En una experiencia publicada, la partida requiere 8 participantes y admite hasta 12.

## 8. Qué revisar y qué enviarme

Para la primera prueba del recorrido, usá **Test / Play** con un cliente.

Para probar alianzas y multijugador:
1. Abrí **Test** y elegí **Server & Clients**.
2. Seleccioná 2 clientes y comenzá la sesión (F7).
3. En `Config.lua`, cambiá temporalmente `MinPlayers = 8` por `MinPlayers = 2` para esa prueba local. El servidor debe iniciar cuando entren ambos clientes.
4. Probá crear alianza, invitar al jugador cercano, aceptar y romper la alianza.
5. Antes de publicar, restaurá obligatoriamente `MinPlayers = 8`.

Roblox Studio permite simular hasta ocho clientes; para revisar esta lógica alcanzan dos. Referencia oficial: https://create.roblox.com/docs/studio/testing-modes

Al pulsar Play, abrí **View → Output**. Si aparece alguna línea roja, copiá el mensaje completo o mandá una captura donde se vea toda la línea. También mandá una captura del mapa en la vista 3D.

No publiques la experiencia todavía. La primera sesión es para corregir errores, revisar el mapa y comprobar que el recorrido completo funcione.

## 9. Verificar perfiles persistentes en una experiencia de prueba

El código ya contiene el guardado de Petals, XP y derechos permanentes. El inventario que llevás dentro de una ronda no se guarda.

1. Hacé esta verificación en una experiencia de prueba separada de producción. Para usar DataStore desde Studio, publicá esa copia de prueba como una experiencia privada si Roblox te lo solicita; no uses el universo de producción.
2. En Studio, abrí **File → Experience Settings → Security**.
3. Activá **Enable Studio Access to API Services** y guardá los cambios.
4. Ejecutá una prueba, salí normalmente y volvé a entrar para confirmar que el perfil puede volver a cargarse.
5. Revisá **View → Output** para mensajes de carga/guardado.

Importante: Roblox advierte que Studio puede acceder a los mismos almacenes de datos que la experiencia publicada. No habilites esta opción para probar contra datos reales de producción. Si DataStore no está disponible en Studio, el prototipo permite probar el recorrido local sin guardar; en un servidor publicado, un perfil que no pueda verificarse no podrá iniciar la expedición.

Referencia oficial: https://create.roblox.com/docs/cloud-services/data-stores

## Importante

La escena actual es un blockout procedural para validar terreno, escala e interacciones. Todavía faltan los modelos finales de dinosaurios, sus animaciones y comportamiento, los assets hero y el pase artístico cinematográfico. El objetivo visual sigue siendo el tráiler conceptual, pero no vamos a declarar esa calidad alcanzada hasta verla y probarla dentro de Studio y en teléfonos reales.

Rojo es una herramienta gratuita y de código abierto; esta guía no requiere activar servicios cloud pagos ni publicar una API key.
