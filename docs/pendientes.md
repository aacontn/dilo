# Pendientes

El plan por fases vive en `/Volumes/SSD 1/Incubator/ingenieria-inversa/informes/02-plan-dilo.md`.
Estado al 2026-11-13: `main` en la 0.14.2 sin la Conversación (`e5c1a99`), instalada en `/Applications` firmada y sin notarizar.

## Por hacer

- 2026-11-13 · Relanzar Dilo y mirar en pantalla que la muesca, el panel de la barra, Ajustes → Claude y los atajos quedaron bien sin la Conversación. Compila y `swift test` pasa; la suite de la app sólo corre en CI. (Alfonso)
- 2026-11-13 · Firmar el acuerdo pendiente en developer.apple.com (notarytool responde 403, «A required agreement is missing or has expired») y correr `scripts/instalar-local.sh` de nuevo para dejar la instalada notarizada. De paso, que el script diga el error: hoy se corta callado en ese paso. (Alfonso)
- 2026-11-11 · Sacar del catálogo `Localizable.xcstrings` las cadenas de la Conversación que quedaron sin uso (Xcode las marca al compilar).
- 2026-11-13 · Mirar el guion nuevo en la ventana con una reunión real (rama `feat/guion-legible`, sin fusionar ni instalar) y decir si alguna frase que se fue era de verdad. (Alfonso)
- 2026-11-13 · No transcribir los silencios en la pasada final: pasar Silero por cada pista y botar las palabras que caen fuera de la voz. Es lo que saca de raíz lo que hoy filtra `FantasmasDelGuion` por texto («Gracias, estamos toda la tua volta» sigue pasando).
- 2026-11-13 · `guion.md` de las reuniones viejas sigue con las líneas de antes hasta que se editen o se afinen de nuevo; la ventana ya las arma bien.
- 2026-11-11 · Reuniones, lo que sigue: resumen al terminar con título y plantillas, ventana de lectura y biblioteca fuera de Ajustes, notas que el resumen expande, hablantes con nombre; después exportar e importar audio.
- 2026-11-11 · Para abrir Dilo como open source: revisar que el historial del repo no tenga nada privado, decir en la licencia que Phonon es CC BY-NC y se baja aparte, reducir Ajustes y Primeros pasos para alguien que no es Alfonso, y rehacer la landing sobre la app nativa.

- 2026-10-31 · Probar Reuniones 0.13.0 en una reunión real (Alfonso): que macOS pregunte por el audio del sistema, que `ellos` suene a velocidad normal y dure lo mismo que `yo` con audífonos Bluetooth en llamada, que los WH-CH720N no bajen a calidad de llamada por culpa de Dilo con la app de la llamada usando otro micrófono, que el vivo avance por las dos pistas, y escribir y dictar una nota sin perder el foco de la llamada. Lista en `docs/design/probar-reuniones-en-vivo.md`.
- 2026-10-31 · Medir en esa reunión la CPU y la RAM del vivo y cuánto va detrás de lo dicho (spec: < 25 % de un núcleo y ≤ 4 s). Con voces de `say` a ritmo real dio 9 % de un núcleo y hasta ~2,5 s.
- 2026-10-31 · Hablantes en el vivo con Nemotron `fast32` (spec F2), y el eco con parlantes: en vivo, lo que el micrófono recapta de los parlantes sale también como «Yo»; la pasada final sí lo saca.

- 2026-10-29 · `VentanaDeLaMuescaTests.elHitTestNilDejaPasarElClicALaVistaDeAbajo` falla en macOS 27 sin que el código haya cambiado: `NSHostingView` sin ventana no reclama el clic. Rehacer el test con una ventana o sacarlo.

- 2026-10-15 · Probar en pantalla la fase 5 (agentes en la muesca, App Intents, MCP, CLI): lista en `docs/design/agentes-en-la-muesca.md`. Nunca tomando el Mac mientras Alfonso lo usa.
- 2026-10-21 · Analizar con rea FluidVoice 1.6.12-beta.1 y Wispr Flow con Notetaker (la descarga de Wispr la hace Alfonso) y devolver `Dilo/taller/` al SSD2.
- 2026-10-21 · Espiga de ExtensionKit; sobrantes (troceo, casos especiales); vista previa estable; regla de música (requiere medir).
- 2026-10-29 · Probar con la app abierta lo de la 0.10.0: reuniones (permiso del audio del sistema, salida intacta con AirPods, las cinco apps de llamada, matar la app grabando, SSD desmontado, dictar durante la reunión, ventana del guion) y Phonon. Nunca tomando el Mac.
- 2026-10-29 · Correr `scripts/comparar-motores.sh` con dictados reales (v3 contra Ultra) y `scripts/banco-reuniones.sh` con reuniones reales etiquetadas, y fijar con esos números la variante recomendada y el diarizador.
- 2026-10-29 · Medir en una reunión de una hora el tiempo hasta el guion (meta < 90 s; Parakeet midió ~150 s por hora por pista en archivos cortos) y la primera compilación de Nemotron (412 s en el M1).
- 2026-10-29 · Probar «envía» al final y la mayúscula según el cursor (apagados) en Slack, Mail y Chrome.
- 2026-10-29 · Avisarle a Gradium que Phonon 0.5.0 no pronuncia la ñ ni la ú (Dilo lo esquiva reescribiendo el texto).

## Por confirmar

- 2026-10-29 · Instalar Rust para exportar Phonon a Core ML (primer audio < 20 ms en el ANE; enlazarlo suma ~4,2 MB). (Alfonso)

- 2026-10-15 · Empujar `main` a GitHub. (Alfonso)
