# Revisión de upstream

Lo escribe la revisión semanal. Sólo lectura: aquí se anota qué hay nuevo y qué
vale portar; lo ya portado se borra de la lista.

Última revisión: **2026-11-25**

## Hasta dónde se revisó

| Qué | Versión | Commit | Novedad |
| --- | --- | --- | --- |
| Árbol de origen (remote `upstream` de `mac`) | v1.0.0 | `6c2f7c6` | nada desde el 2026-10-17 (compare: 0 commits) |
| Upstream del repo Tauri (remote `upstream` de `app`) | v0.10.2, `main` en `bdb68c8` | `a822741` | 0.10.2 (2026-11-24) y 2 commits sin publicar |
| FluidAudio | v0.18.4 (`e0c6103`), `main` en `e2ea498` | — | sin release nuevo; 18 commits sin publicar |

Dilo sigue fijando FluidAudio en **0.18.0** (`DiloCore/Package.swift`, `exact:`).

## Vale portar

### 1. Subir FluidAudio de 0.18.0 a 0.18.4 — M

Toca `DiloCore/Package.swift`, los dos `Package.resolved` (`DiloCore/` y
`Dilo.xcodeproj/…/swiftpm/`) y `scripts/taller-voces/`. El cambio de versión es
S; lo que lo hace M es volver a medir con `dilo-banco-reuniones` y
`dilo-comparar-motores`, porque cambian valores de fábrica (VBx, refuerzo).

Lo que llega solo con la versión:

- **El CTC salía todo en blanco en M1/M4 con macOS 27.0.1** (0.18.1, #1079).
  Afecta a `DiloEngines/RefuerzoDeTusPalabras.swift`, que viene apagado de
  fábrica (`diloTusPalabrasEnParakeet`): sólo importa si se vuelve a medir
  con `--tus-palabras`, y esa medición en el M1 no vale sin este arreglo.
- Refuerzo de vocabulario: no empuja contra una palabra que el modelo oyó con
  confianza, conserva la puntuación y los nombres alrededor del reemplazo, la
  extracción es ~3× más rápida (0.18.1, 0.18.2) y, en 0.18.4, los pisos de
  rescate (0,30 una palabra, 0,50 un tramo) vienen encendidos y la puntuación
  no cuenta para la confianza (#1152, #1153): menos cambios falsos. Mismo
  archivo; medir.
- Parakeet en archivos largos: recupera el habla del principio que se perdía
  y repara las costuras (0.18.2, #1056, #1061); en 0.18.4 una ventana que
  termina en pausa conserva su punto final (#1111). Reuniones,
  `DiloEngines/ParakeetEngine+Reuniones.swift:81`.
- `transcribe(url)` y `transcribe(muestras)` remuestrean igual (0.18.4, #1134;
  ajuste `ASRConfig.resamplerQuality`, `.balanced` de fábrica). Dilo usa las
  dos: `ParakeetEngine+Reuniones.swift:81` (url) y `ModeloDeVoz.swift:161`
  (muestras). Hasta ahora una reunión y un dictado del mismo audio podían
  diferir por eso.
- Con `language: .spanish`, `€` y `£` dejan de filtrarse como si fueran de
  otro alfabeto (0.18.3, #1120). `DiloEngines/ModeloDeVoz.swift:161` y `:190`.
- Sortformer predice todos los cuadros, también audio de menos de 30 s y la
  cola (0.18.2, #1091). `DiloHablantes/SeparacionDeVoces.swift:154–190`.
- El diarizador offline suelta las salidas de Core ML tras cada lote de
  `embedSpans` (0.18.4, #1148): la memoria crecía con cada reunión.
  `DiloHablantes/SeparacionDeVoces.swift:64` y `:94`.
- Descargas: una interrumpida se retoma (0.18.2, #1090) y un bundle compilado
  sin programa o pesos se vuelve a bajar en vez de reventar Core ML (0.18.4,
  #1150). `DiloEngines/ParakeetModelStore.swift`.

Lo que pide una decisión o código:

- **VBx deja de entregar segmentos exclusivos** (0.18.2, #1081): Dilo crea
  `OfflineDiarizerManager(config: .default)` en
  `DiloHablantes/SeparacionDeVoces.swift:64` y `:94`, así que empezará a
  recibir solapes. O el guion los tolera, o se fija `exclusiveSegments: true`
  a mano. S.
- **CAM++ `_v2`** (0.18.2, #1094, #1099; EER de 4,67 % a 2,85 %):
  `DiloHablantes/HuellasDeVoz.swift` baja otro modelo y las huellas nuevas no
  se comparan con las viejas. Hoy sólo lo usa `dilo-banco-reuniones`. S.
- `VocabularyBoostingSession` ya lee el tokenizer junto a los `CtcModels`
  cargados de otra carpeta (0.18.3, #1126): se puede sacar el rodeo de
  `RefuerzoDeTusPalabras.swift:86–92`. S, opcional.
- Nemotron ASR en streaming compila en el Neural Engine de M2/M3 (0.18.4,
  #1145, #1171; primera carga de 311 s a 12 s). Sólo lo toca el banco que
  compara Parakeet v3, Ultra y Nemotron (`DiloCore/Package.swift:35`): la
  medición de Nemotron en un M2/M3 no valía antes. S, sólo volver a medir.

### 2. Esperar en `main` de FluidAudio (saldrá como 0.18.5)

- El joint de TDT v3 respalda sus salidas top-K y se salta el camino lento de
  Core ML (#1168): es el Parakeet v3 del dictado, `ModeloDeVoz.swift`. Gratis
  al subir; medir latencia.
- El refuerzo informa dónde aplicó cada reemplazo (#1176) y copia el audio del
  CTC en bloque (#1173): con lo primero `RefuerzoDeTusPalabras.swift` podría
  mostrar qué palabra propia corrigió. S cuando salga.
- `AudioConverter` reutiliza su `AVAudioConverter` (#1165): sólo
  `scripts/taller-voces`.
- El decodificador RNNT unificado reutiliza sus tensores y respalda sus
  salidas (#1174; joint de 112 a 47 µs por llamada): sólo lo usa el banco
  `DiloCore/Sources/dilo-comparar-motores/main.swift` (Ultra). Al subir, la
  comparación de velocidad entre Parakeet v3 y Ultra hay que repetirla. S,
  sólo volver a medir.
- Paradee-8M v1.3 ya salió en 0.18.4 con una voz en español (`em_alex`,
  #1161): sólo para probar en `scripts/taller-voces`; el trait `TTS` sigue
  sin caber en la app.

### 3. Ideas del upstream Tauri (como idea, nunca como código)

- No pegar una transcripción que es sólo un punto (#2434). Mirar
  `DiloCapabilities/PoliticaDeEntrega.swift`. S.
- Clasificar toque o mantener por la hora del evento de teclado, no por
  cuándo se procesa (#2097). Comprobar `Dilo/Input/GlobalKeyEventMonitor.swift`. S.
- Decir cuando el micrófono entrega sólo silencio (#2486): Dilo ya lo mide
  (`MedidaDeToma.segundosEnCero`); confirmar que la muesca lo dice.
- Plazo de 60 s al post-proceso y tiempo límite al pedir la lista de modelos:
  para los proveedores.
- Los sonidos de inicio y fin no sonaban en audífonos Bluetooth que aceptan
  búferes chicos (#2525). Allá era su librería de audio; Dilo usa `NSSound`
  (`Dilo/CoreHUD/HUDSounds.swift`), así que sólo vale probarlo una vez con
  audífonos Bluetooth.

## Sin interés

- Árbol de origen: sin commits nuevos ni releases desde v1.0.0.
- Upstream Tauri: traducciones al tailandés, húngaro y armenio; Linux,
  Wayland, X11, Windows, WebView2, Opus, conversión de escritura china;
  banderas de control remoto en arranque en frío (#2557, atajo de sistema en
  Wayland); ID estable del ícono de bandeja (#2563).
- Limpiar permisos de accesibilidad viejos antes de volver a pedirlos (#2057):
  **descartada**. Allá lo revirtieron en 0.10.2 (#2552) porque en macOS 26
  dejaba a la app sin aparecer en Accesibilidad y bloqueaba la instalación
  (#2546). Dilo no hace `tccutil reset`; que siga así.
- FluidAudio: Kokoro ANE (vocoder fp32, enrutado propio), Pocket TTS, Cohere
  japonés y chino, tdtJa, Parakeet EOU `rearm`, encoder dividido de Nemotron
  multilingüe, letras checas y eslovacas, NemoTextProcessing 0.3.4 (no cabe en
  la app, ver `DiloText/TextoParaLeer.swift`), CLI `--files-from`, showcase
  del README. Phonon-2.5 era TTS, no ASR: se saca de la lista.
