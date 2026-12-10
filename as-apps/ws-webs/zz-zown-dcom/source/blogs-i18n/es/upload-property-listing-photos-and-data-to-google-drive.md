---
title: Subir fotos y datos de propiedades a Google Drive
date: 2026-06-30
excerpt: Un enlace, una app sencilla y ligera. Cualquiera sube fotos y datos de formulario a su propio Google Drive.
---

**Requisitos:** Una cuenta de Google y una cuenta gratuita de Cloudflare. Eso es todo.

Comparte un enlace. La gente lo abre, se conecta con Google, llena un formulario corto y sube fotos. Todo va directo a su propio Google Drive. Sin servidor. Sin cuotas de almacenamiento. Sin app que instalar.

## Contenido almacenado en Drive

Cada subida crea una carpeta con marca de tiempo. Dentro: las fotos y un pequeño archivo de datos con cada campo del formulario guardado — tipo de propiedad, precio, área, habitaciones, baños, dirección y más.

La carpeta vive en el Drive del propio usuario. Es suya.

## Notificación por correo: opcional

Hay una opción en `config.js`: `autoShare`.

Ponla en `true`. Cada subida se comparte automáticamente a tu Gmail. Todos los anuncios llegan a un solo lugar, en tu Drive, sin pedirle a nadie que te envíe nada.

Ponla en `false`. Cada persona mantiene su subida privada. Tú no la ves. Ideal para equipos internos donde cada uno gestiona sus propios archivos.

## Formulario totalmente personalizable

El formulario viene listo para inmuebles: tipo de propiedad, precio, área, habitaciones, baños, características, dirección, estado. Puedes cambiar cualquier etiqueta, agregar opciones, eliminar campos que no necesitas. Un solo archivo. Sin código.

## Sin servidor ni costos adicionales

Es una app de navegador pura. Funciona en una pestaña del navegador. Sin backend. Sin base de datos. Sin factura mensual.

La alojas gratis en Cloudflare Pages. La configuración toma unos 15 minutos, una sola vez. Luego compartes el enlace y funciona solo.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload tool">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD TOOL</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Escribe tu correo. Te enviamos un enlace con un archivo zip. Dentro, los archivos principales:
> - `config.js` — el único archivo que editas
> - `index.html` — la interfaz de la app
> - `browser-upload.js` — toda la lógica
> - `service-worker.js` — caché PWA (actualiza versión en cada redespliegue)
> - `deploy.js` — un comando: actualiza versión de caché y despliega
> - `how-to-set-up.md` — guía de configuración, de cero a listo
> - `how-to-use-it.md` — referencia de despliegue y uso

Abre `how-to-set-up.md` primero. Te guía paso a paso — proyecto en Google Cloud, clave OAuth, una edición en `config.js`, y despliegue. Sin necesidad de saber código.

Las fotos dejan de perderse en hilos de correo. Los datos dejan de vivir en las notas de alguien. Un enlace y todo está en Drive, organizado, desde el primer día.

Fotos en Drive, bandeja de entrada tranquila, datos donde deben estar — si eso te salvó el día, invítame un taco. No pido mucho, solo combustible para seguir armando herramientas.

Donar es tu decisión. Significa mucho. Gracias.
