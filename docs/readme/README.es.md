<p align="center"><img src="../../assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity Language Pack

[English](../../README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | **Español** | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

Cambio nativo del idioma de la interfaz para la app de escritorio Google Antigravity en Windows y macOS. Elige un idioma en **Configuración > Apariencia > Idioma de la interfaz**. El cambio se aplica al instante, sin reiniciar.

Proyecto comunitario no oficial. Sin relación con Google.

<p align="center"><img src="../../assets/screenshots/es.png" width="800" alt="Antigravity en español"></p>

## Idiomas

Inglés, chino simplificado, chino tradicional, japonés, coreano, español, francés, alemán, portugués (Brasil), ruso, o seguir el idioma del sistema.

Cada idioma incluye más de 5400 cadenas y 127 plantillas para texto dinámico (cantidades, duraciones, cuotas).

## Instalación

Descarga el paquete más reciente desde [Releases](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/releases).

El instalador primero te pide un idioma: elígelo con las flechas arriba y abajo y pulsa Intro. Ese idioma se usa en el instalador y como idioma de Antigravity.

Si la instalación termina bien, el instalador limpia lo que descargaste: la carpeta descomprimida se elimina al cerrar su ventana, y también los zip `agy-i18n-*` y las versiones antiguas descomprimidas que estén junto a ella. Para conservarlos, añade `-KeepDownloads` (Windows) o `--keep-downloads` (macOS).

**Aviso de estrella.** Al terminar una instalación en la ventana del instalador, este ofrece dar una estrella al proyecto en GitHub. Si la CLI de GitHub (`gh`) está instalada y con sesión iniciada, al pulsar Intro se da la estrella con tu cuenta de GitHub; si no, Intro abre la página de GitHub. Pulsa `n` para omitirlo. Solo pregunta una vez, y nunca con `-NonInteractive` (Windows) o `--non-interactive` (macOS).

### Windows

1. Descomprime `agy-i18n-<version>-windows.zip`. Si Control inteligente de aplicaciones está activado, haz clic derecho en el zip, abre Propiedades y marca **Desbloquear** antes de descomprimir.
2. Cierra Antigravity por completo, incluido el icono de la bandeja del sistema.
3. Ejecuta `install.cmd`.

### macOS

1. Descomprime `agy-i18n-<version>-macos.zip`.
2. Cierra Antigravity.
3. Ejecuta `install.command`. Si macOS lo bloquea, haz clic derecho y elige Abrir, o ejecuta `bash install.command`.
4. Si macOS indica que se impidió a Terminal modificar apps, permite Terminal en **Configuración del Sistema > Privacidad y seguridad > Administración de apps** y vuelve a ejecutarlo.

### Instalar con un agente de IA

Pega esto en un agente de programación con IA (por ejemplo, el agente de Antigravity). Descarga y verifica el paquete y abre el instalador; tú eliges el idioma y cierras Antigravity.

```text
Instala el paquete de idioma para Antigravity (https://github.com/AntigravityLanguagePack/AntigravityLanguagePack) en este equipo:
1. Comprueba el sistema operativo. Solo se admiten Windows y macOS; en cualquier otro, detente y avísame.
2. Lee https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest y descarga agy-i18n-<versión>-windows.zip o agy-i18n-<versión>-macos.zip en mi carpeta Descargas.
3. Calcula el SHA-256 del archivo y compáralo con el campo "digest" de ese archivo en los datos de la versión. Si no coinciden, borra el archivo y detente.
4. Descomprímelo junto al zip. En Windows, ejecuta antes Unblock-File sobre el zip.
5. Abre el instalador en una ventana nueva en lugar de ejecutarlo aquí. Windows: Start-Process "<carpeta descomprimida>\install.cmd". macOS: open "<carpeta descomprimida>/install.command". No cierres ni fuerces el cierre de Antigravity; el instalador espera a que yo lo cierre.
6. Dime que elija mi idioma en la ventana del instalador y que cierre Antigravity cuando lo pida. Al final, el instalador pregunta si quiero dar una estrella al proyecto en GitHub.
```

## Desinstalación

- Windows: abre **Configuración > Aplicaciones**, busca "Paquete de idioma de Antigravity" y elige **Desinstalar**. O pulsa Win+R, pega `%LOCALAPPDATA%\agy-i18n\uninstall.cmd` y pulsa Intro.
- macOS: haz doble clic en **Desinstalar paquete de idioma de Antigravity** en la carpeta Aplicaciones de tu carpeta de inicio (en el Finder, pulsa Mayúsculas+Comando+H y abre Aplicaciones). O ejecuta `bash ~/Library/Application\ Support/agy-i18n/uninstall.command` en Terminal.

El `app.asar` original se reconstruye byte a byte y se verifica con SHA-256.

## Actualizaciones y autorreparación

Las actualizaciones de Antigravity reemplazan `app.asar`, lo que elimina el paquete de idioma. Dos mecanismos lo restauran:

- **Puente de actualización.** Cuando Antigravity instala una actualización, un script de un solo uso espera al instalador, vuelve a aplicar el paquete y reinicia Antigravity.
- **Autorreparación** (activada por defecto). Windows: una tarea programada `\agy-i18n\AutoHeal` se ejecuta al iniciar sesión y cada 5 minutos. macOS: un LaunchAgent `com.agy-i18n.autoheal` se ejecuta cuando cambia `app.asar` y cada 5 minutos. Cada ejecución tarda milisegundos y termina. Si Antigravity está abierto, espera a que lo cierres; nunca mata el proceso.

**Actualizaciones del paquete de idioma** (activadas por defecto). La tarea de autorreparación también comprueba en GitHub si hay una nueva versión del paquete, como máximo una vez cada 12 horas. La nueva versión se descarga, se verifica con la suma SHA-256 que GitHub publica para cada versión y se instala en segundo plano la próxima vez que Antigravity esté cerrado; una notificación te avisa cuando termina. Para desactivarlo, ejecuta el instalador con `-NoAutoUpdate` (Windows) o `--no-auto-update` (macOS). Las versiones anteriores a la 1.4.3 no se actualizan solas: instala manualmente la 1.4.3 o posterior una vez.

Registros: `%LOCALAPPDATA%\agy-i18n\logs` (Windows), `~/Library/Application Support/agy-i18n/logs` (macOS).

## Cómo funciona

- El parcheador añade archivos a `app.asar` y agrega una línea `require` a la entrada principal. No se mueve ningún byte original.
- Un preload de sesión se ejecuta en un mundo aislado antes de los scripts de la página. Sin puerto de depuración ni proceso residente. El paquete en sí nunca se conecta a internet; solo la comprobación de actualizaciones descrita arriba contacta con GitHub.
- Solo se traducen las páginas propias de Antigravity. Las páginas del navegador integrado y los sitios externos se ignoran.
- El texto se reemplaza en los nodos de texto existentes; nunca se añaden ni se eliminan nodos. Volver al inglés restaura el texto original.
- El código, las terminales, los editores, los mensajes del chat y los títulos de las conversaciones nunca se traducen.
- El selector de idioma clona una fila de menú desplegable nativa de la página de Configuración, por lo que coincide con las fuentes y el estilo de la app.
- Los menús nativos, los menús de la bandeja y los cuadros de diálogo se traducen mediante menús sombra, así las búsquedas de etiquetas propias de Antigravity siguen funcionando.
- La instalación se detiene si la comprobación de integridad ASAR de Electron está activada.

## Seguridad

- Inicia Antigravity con la variable de entorno `AGY_I18N=off` para omitir por completo el paquete de idioma.
- Cualquier error dentro del paquete deja la interfaz en inglés; nunca impide que Antigravity se inicie.
- Reinstalar Antigravity con el instalador oficial siempre restaura la app original.

## Traducciones faltantes

Las nuevas versiones de Antigravity añaden texto nuevo. Para reportarlo:

1. Abre Antigravity y visita las páginas que muestran texto en inglés.
2. Ejecuta `extract-strings.cmd` o `node src/extract-strings.js`.
3. Adjunta a [un issue](https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues/new?template=missing-translation.yml) el archivo `agy-missing-strings.json` generado en tu escritorio.
4. Añade una captura de pantalla del texto sin traducir. Antes de subirla, recorta o difumina la información personal, como tu nombre, correo electrónico, foto de perfil, títulos de conversaciones, rutas de archivos y nombres de proyectos.

La herramienta solo lee la caché local de la interfaz y `app.asar`, y no cambia nada.

## Desarrollo

```bash
npm install
npm test                                              # unit tests
ELECTRON_BIN=/path/to/electron node test/e2e/run.js   # end-to-end test in real Electron (needs xvfb)
PWSH=/path/to/pwsh bash test/e2e/ps-test.sh           # Windows install/update/uninstall flow
bash test/e2e/mac-test.sh                             # macOS install/update/uninstall flow
npm run release                                       # build release zips
```

Al subir `version` en `package.json` y hacer push a `main` se publica una versión mediante GitHub Actions.

## Limitaciones

- Solo la app de escritorio. El IDE de Antigravity (fork de VS Code) aún no es compatible.
- El texto añadido en nuevas versiones de Antigravity permanece en inglés hasta que se actualice el diccionario.

## Licencia

MIT
