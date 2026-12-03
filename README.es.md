<p align="center"><img src="assets/logo.svg" width="128" alt="Antigravity Language Pack logo"></p>

# Antigravity Language Pack

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | **Español** | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português (Brasil)](README.pt-BR.md) | [Русский](README.ru.md)

Cambio nativo del idioma de la interfaz para la app de escritorio Google Antigravity en Windows y macOS. Elige un idioma en **Configuración > Apariencia > Idioma de la interfaz**. El cambio se aplica al instante, sin reiniciar.

Proyecto comunitario no oficial. Sin relación con Google.

## Idiomas

Inglés, chino simplificado, chino tradicional, japonés, coreano, español, francés, alemán, portugués (Brasil), ruso, o seguir el idioma del sistema.

Cada idioma incluye más de 4200 cadenas y 127 plantillas para texto dinámico (cantidades, duraciones, cuotas).

## Instalación

Descarga el paquete más reciente desde [Releases](https://github.com/Lucas0623z/AntigravityLanguagePack/releases).

### Windows

1. Descomprime `agy-i18n-<version>-windows.zip`. Si Control inteligente de aplicaciones está activado, haz clic derecho en el zip, abre Propiedades y marca **Desbloquear** antes de descomprimir.
2. Cierra Antigravity por completo, incluido el icono de la bandeja del sistema.
3. Ejecuta `安装.cmd` (instalar).

No se necesita Node.js ni permisos de administrador.

Opciones de `scripts\install.ps1`:

| Opción | Descripción |
|---|---|
| `-Locale <code>` | Idioma inicial: `zh-CN`, `zh-TW`, `ja`, `ko`, `es`, `fr`, `de`, `pt-BR`, `ru`, `en`, `system`. Predeterminado: `zh-CN`. |
| `-AppDir <path>` | Carpeta de instalación de Antigravity, si no está en la ubicación predeterminada. |
| `-NoAutoHeal` | No registra la tarea de autorreparación. |
| `-NonInteractive` | No muestra preguntas. |

### macOS

1. Descomprime `agy-i18n-<version>-macos.zip`.
2. Cierra Antigravity.
3. Ejecuta `安装.command` (instalar). Si macOS lo bloquea, haz clic derecho y elige Abrir, o ejecuta `bash 安装.command`.
4. Si macOS indica que se impidió a Terminal modificar apps, permite Terminal en **Configuración del Sistema > Privacidad y seguridad > Administración de apps** y vuelve a ejecutarlo.

La app no se vuelve a firmar. La firma de Google se deja tal cual y vuelve a ser totalmente válida al desinstalar.

## Desinstalación

- Windows: ejecuta `%LOCALAPPDATA%\agy-i18n\卸载.cmd` (desinstalar).
- macOS: ejecuta `~/Library/Application Support/agy-i18n/卸载.command` (desinstalar).

El `app.asar` original se reconstruye byte a byte y se verifica con SHA-256.

## Actualizaciones y autorreparación

Las actualizaciones de Antigravity reemplazan `app.asar`, lo que elimina el paquete de idioma. Dos mecanismos lo restauran:

- **Puente de actualización.** Cuando Antigravity instala una actualización, un script de un solo uso espera al instalador, vuelve a aplicar el paquete y reinicia Antigravity.
- **Autorreparación** (activada por defecto). Windows: una tarea programada `\agy-i18n\AutoHeal` se ejecuta al iniciar sesión y cada 5 minutos. macOS: un LaunchAgent `com.agy-i18n.autoheal` se ejecuta cuando cambia `app.asar` y cada 5 minutos. Cada ejecución tarda milisegundos y termina. Si Antigravity está abierto, espera a que lo cierres; nunca mata el proceso.

Registros: `%LOCALAPPDATA%\agy-i18n\logs` (Windows), `~/Library/Application Support/agy-i18n/logs` (macOS).

## Cómo funciona

- El parcheador añade archivos a `app.asar` y agrega una línea `require` a la entrada principal. No se mueve ningún byte original.
- Un preload de sesión se ejecuta en un mundo aislado antes de los scripts de la página. Sin puerto de depuración, sin proceso residente, sin acceso a la red.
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
2. Ejecuta `提取未翻译文案.cmd` (extraer textos sin traducir, Windows) o `node src/extract-strings.js`.
3. Adjunta a un issue el archivo `agy-missing-strings.json` generado en tu escritorio.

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
- La versión para macOS no se ha probado en un Mac real.
- El texto añadido en nuevas versiones de Antigravity permanece en inglés hasta que se actualice el diccionario.

## Licencia

MIT
