---
title: Ejecuta Comandos En Vivo, En Una Pestaña Del Navegador O Un Panel Flotante
date: 2026-07-09
excerpt: Escribe o pega un comando, y míralo correr en vivo. En una pestaña del navegador, o en un pequeño panel flotante. Tú eliges.
---

**Requisitos:** Windows, macOS o Linux, y una app gratis llamada Node.js. Eso es todo.

Escribe un comando. Dale a ejecutar. Míralo correr en vivo. Sin buscar ventanas de terminal por todos lados. Sin perder el historial al cerrarlo.

## El Método Tradicional

Abres una terminal. Ejecutas un comando. Cierras la ventana. La próxima vez, lo escribes todo de nuevo.

Diez comandos, diez ventanas. Pierdes la cuenta de cuál hace qué.

## Dos Modalidades De Ejecución

Elige la que se ajuste a tu momento.

- **Pestaña del navegador.** Ábrelo como una web. Ejecuta varios comandos en pestañas separadas, una junto a otra.
- **Panel flotante.** Una ventana pequeña, siempre encima. No estorba, pero se queda cerca.

Ambos ejecutan los mismos comandos. Ambos guardan el mismo historial. Cambia entre ellos cuando quieras.

## Funcionalidades Incluidas

- **Salida en tiempo real.** Mira un comando ejecutarse en tiempo real, sin esperar a que termine.
- **Múltiples pestañas.** Cada pestaña tiene su propia terminal, su propia carpeta, su propio historial.
- **Historial persistente.** Cada comando que ejecutas se guarda. Haz clic en cualquiera anterior para volver a ejecutarlo.
- **Comandos favoritos.** Marca un comando con estrella, dale una etiqueta y un color. Encuéntralo rápido la próxima vez.
- **Explorador de archivos.** Elige un script haciendo clic, sin escribir la ruta completa.
- **Modo de supervisión.** Apunta a un archivo o carpeta. Vuelve a ejecutar tu comando en el momento en que algo cambie.
- **Búsqueda integrada.** Encuentra cualquier palabra, en cualquier salida pasada, en cualquier pestaña.

Nada sale de tu PC. Sin cuenta, sin nube, sin subir nada. Corre en tu máquina, para tu máquina.

<div class="wrap-form">
<form class="cont-form" data-msg="command line runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CLI RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Escribe tu correo. Te enviamos el enlace de un zip. Dentro, una carpeta, `command-line-local-runner/`:
> - `00-start/` — lanzador de doble clic, un archivo por sistema operativo
> - `cli-run/` — la herramienta en sí, versión navegador
>   - `css/` — estilos (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`)
>   - `js/` — lógica (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `init-startup.js`)
>   - `server.js`, `index.html` — los archivos de la app
> - `cli-run-mini/` — versión panel flotante (`main.js`, `preload.js`, `package.json`)
> - `.10-documents/` — guía de instalación y pasos de uso

No deberías necesitar diez ventanas de terminal para ejecutar diez comandos. Una pestaña, o un panel pequeño, hace el trabajo.

Elige tu vista, ejecuta tus comandos, y sigue con tu día. Si esto te salvó de rebuscar en el historial de la terminal, un churro me alegraría el día.

Donar mantiene esta herramienta gratis. Gracias.
