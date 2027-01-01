# Crear un plugin para WetNotes

- [Estructura](#estructura)
- [plugin.json](#pluginjson)
- [Capturas](#capturas)
- [Empaquetar en ZIP](#empaquetar-en-zip)
- [Plugins en Lua](#plugins-en-lua)
- [Plugins en JavaScript](#plugins-en-javascript)

Hay dos tipos, según la extensión del archivo principal:

| | Lua (`main.lua`) | JavaScript (`main.js`) |
| --- | --- | --- |
| Dónde corre | En su propio hilo, dentro de WebAssembly | Dentro de la aplicación |
| Qué alcanza | Solo el documento abierto | Todo: archivos, programas, interfaz |
| Si se cuelga | Se detiene a los 3 segundos y el editor sigue igual | Puede bloquear el editor |
| Para qué | Casi todo | Integraciones grandes, como Git |

Empieza por Lua salvo que necesites algo que no ofrece.

## Estructura

```
mi-plugin/
├── plugin.json     obligatorio
├── main.lua        obligatorio (o main.js)
├── icon.svg        opcional: icono de 24×24
├── style.css       opcional: solo útil en JavaScript
├── assets/         opcional: datos que lee tu plugin (solo JavaScript)
└── README.md       opcional: se muestra en el gestor
```

El icono se usa como silueta y toma el color del tema: dibuja en negro sobre transparente.

## plugin.json

```json
{
  "id": "mi-plugin",
  "name": "Mi plugin",
  "version": "1.0.0",
  "description": "Una frase que diga qué hace.",
  "author": "Tu nombre",
  "main": "main.lua",
  "minApp": "0.2.0"
}
```

| Campo | Obligatorio | Descripción |
| --- | --- | --- |
| `id` | Sí | Identificador único: minúsculas, números y guiones, hasta 60 caracteres. La carpeta del catálogo se llama igual |
| `name` | Sí | Nombre visible |
| `version` | Sí | Tres números: `1.0.0`. Si sube, se ofrece como actualización |
| `description` | Sí | Una frase para la lista |
| `main` | Sí | Archivo principal, `.lua` o `.js` |
| `author` | No | Quién lo hace |
| `style` | No | Hoja de estilos. Solo en JavaScript |
| `minApp` | No | Versión mínima de WetNotes |
| `tools` | No | Programas que necesita (ver abajo). Solo en JavaScript |
| `shots` | No | Textos de las capturas del catálogo (ver abajo) |

### Programas externos

Un plugin puede pedir un programa que no venga en el sistema. WetNotes lo descarga al instalar el plugin, comprueba su huella y lo descomprime en su propia carpeta `tools/<name>`. No instala nada en Windows. Al quitar el plugin, se borra.

```json
"tools": [
  {
    "name": "git",
    "url": "https://github.com/…/MinGit-64-bit.zip",
    "sha256": "huella del ZIP",
    "size": 52686313,
    "unless": "git"
  }
]
```

Solo se admiten archivos publicados en `https://github.com/`. Con `unless`, no se descarga si ese programa ya está en el equipo.

Valen `.zip`, `.vsix`, `.tar.gz`, `.gz` y `.exe`. Si lo descargado es el propio programa (`.gz` o `.exe`), pon en `bin` el nombre con el que se guarda, por ejemplo `"bin": "ruff.exe"`.

## Capturas

En el catálogo, cada plugin enseña cómo funciona con tres o cuatro capturas. Van en la raíz de este repositorio, no dentro del plugin, para que instalarlo siga siendo rápido:

```
capturas/
└── mi-plugin/
    ├── 1.webp
    ├── 2.webp
    └── 3.webp
```

El texto de cada una va en `plugin.json`, en el mismo orden:

```json
"shots": ["El panel con los resultados", "Filtrar por color", "Exportar la lista"]
```

Mejor a 1440 × 900 y en WebP. Cada una puede ocupar 400 KB como mucho. Usa datos inventados y comprueba que no salga ninguna ruta, correo ni nombre real.

## Empaquetar en ZIP

Comprime la carpeta del plugin. `plugin.json` puede estar **en la raíz del ZIP** o **dentro de una única carpeta**; las dos formas valen:

```
mi-plugin.zip              mi-plugin.zip
├── plugin.json            └── mi-plugin/
└── main.lua                   ├── plugin.json
                               └── main.lua
```

En PowerShell:

```powershell
Compress-Archive -Path .\mi-plugin\* -DestinationPath .\mi-plugin.zip
```

Límites: 60 MB el ZIP y 180 MB descomprimido. Se rechaza entero si algún archivo apunta fuera de la carpeta. Si ya hay un plugin con el mismo `id`, se sustituye y conserva sus ajustes.

Al instalar, WetNotes enseña qué plugin es y qué acceso tiene, y pide confirmación.

## Plugins en Lua

Lua 5.4. El archivo se ejecuta una vez al activarse: registra ahí comandos, paneles y eventos.

```lua
wet.command {
  id = "saludar",
  title = "Saludar",
  keys = "Ctrl+Alt+H",        -- opcional
  menu = true,                -- opcional: también con el botón derecho en el texto (desde WetNotes 0.6)
  run = function()
    wet.editor.replace("Hola desde " .. wet.editor.name())
  end,
}
```

El comando aparece en la paleta (`Ctrl+Shift+P`), en el menú Plugins y en los ajustes de atajos.

### Documento

| Función | Devuelve o hace |
| --- | --- |
| `wet.editor.text()` | Texto completo. Vacío si pasa de 5 MB |
| `wet.editor.lines()` | Lista de líneas |
| `wet.editor.selection()` | Texto seleccionado, o `""` |
| `wet.editor.cursor()` | Línea y columna, desde 1 |
| `wet.editor.selected_lines()` | Primera y última línea de la selección (desde WetNotes 0.6) |
| `wet.editor.name()` · `path()` · `language()` | Título, ruta (o `nil`) y lenguaje |
| `wet.editor.replace(texto)` | Sustituye la selección o inserta en el cursor |
| `wet.editor.set_text(texto)` | Sustituye todo el documento |
| `wet.editor.replace_lines(a, b, texto)` | Sustituye de la línea `a` a la `b`. `texto` puede ser una lista de líneas |
| `wet.editor.goto_line(n)` | Va a la línea |
| `wet.editor.highlight(lista, color)` | Resalta. Cada elemento: `{ line = 3, text = "opcional", color = "#ef6b6b" }`. Con `{}` se quita |

Los cambios se pueden deshacer con `Ctrl+Z`. Lo que se lee es una foto del documento tomada al llamar a tu función: tras un `replace`, `text()` no cambia hasta la siguiente llamada.

### Interfaz

| Función | Hace |
| --- | --- |
| `wet.notify(texto, tipo)` | Aviso breve. `tipo`: `"ok"`, `"error"` o nada |
| `wet.status(texto, ayuda)` | Texto en la barra de estado. Con `""` se oculta |
| `wet.ask(título, etiqueta, valor, fn)` | Pide un texto y llama a `fn(respuesta)` |
| `wet.pick(título, lista, fn)` | Da a elegir y llama a `fn(posición)` |
| `wet.open(texto, nombre, lenguaje)` | Abre una pestaña nueva |
| `wet.copy(texto)` | Copia al portapapeles |
| `print(...)` | Escribe en la consola de desarrollo |

### Panel lateral

Un plugin puede tener un panel. Su icono (`icon.svg`) aparece en el lateral; cada persona puede ocultarlo en Preferencias.

```lua
wet.panel {
  title = "Mi panel",
  render = function()
    return {
      { type = "heading", text = "Resultados" },
      { type = "item", text = "Línea 3", detail = "3", color = "#5cc77a", run = function() wet.editor.goto_line(3) end },
      { type = "input", placeholder = "Filtrar", value = "", change = function(v) end },
      { type = "toggle", text = "Activado", value = true, change = function(v) end },
      { type = "button", text = "Actualizar", run = function() wet.refresh() end },
      "Un texto suelto",
    }
  end,
}
```

Un `item` admite también `remove = function() end`: añade una × para quitarlo (desde WetNotes 0.6).

Se repinta al cambiar el documento o la pestaña. `wet.refresh()` lo repinta cuando quieras.

### Eventos y tiempo

```lua
wet.on("open", function() end)     -- al cambiar de pestaña
wet.on("change", function() end)   -- al editar, agrupado cada 0,4 s
wet.on("save", function() end)     -- al guardar
wet.after(1000, function() end)    -- una vez, pasados los milisegundos
```

### Guardar ajustes

```lua
wet.store.set("color", "azul")
local color = wet.store.get("color", "rojo")   -- el segundo valor es el de por defecto
```

### En dos idiomas

`wet.lang` es `"es"` o `"en"` (desde WetNotes 0.5). Los textos del catálogo van en `plugin.json`, dentro de `"en": { "name", "description", "shots" }`, y la descripción larga en `README.en.md`.

### Lo que no hay

`io`, `require`, `debug`, `dofile`, `os.execute` y `os.getenv` no existen. No hay acceso a la red ni a otros archivos. Un plugin tiene 128 MB de memoria y 3 segundos por llamada; si se pasa, se detiene y se avisa.

## Plugins en JavaScript

Un módulo ES que exporta `activate`. Tiene acceso completo, así que WetNotes lo avisa al instalarlo.

```js
const { app, h, toast } = __wetnotes('wetnotes');

export function activate(ctx) {
  ctx.command([{ id: 'hola', label: 'Saludar', keys: 'Ctrl+Alt+H', run: () => toast(`Hola desde ${app.active.title}`) }]);
  ctx.contribute({
    panel: { id: ctx.id, title: 'Mi panel', icon: '<svg …>', el: h('div', {}, 'Contenido') },
  });
}
```

### ctx

| Miembro | Para qué |
| --- | --- |
| `ctx.command(lista)` | Comandos: `{ id, label, keys, run, when, checked }` |
| `ctx.contribute(objeto)` | Añade piezas a la interfaz (tabla siguiente). Devuelve una función para quitarlas |
| `ctx.on(fn)` | Cambios en la aplicación: `fn(qué, { tab, keys })`. `qué` es `active`, `doc`, `saved`, `tabs`, `settings`…; `tab`, la pestaña de la que se trata, y `keys`, los ajustes que han cambiado |
| `ctx.store.get(clave, defecto)` · `set(clave, valor)` | Ajustes del plugin |
| `ctx.onDispose(fn)` | Limpieza al desactivar. Lo registrado con `ctx` se quita solo |
| `ctx.show(vista)` | Abre una vista en la zona principal: `{ id, title(), icon, el, dirty(), save(), onClose() }`. Si `dirty()` dice que hay cambios, WetNotes pregunta antes de cerrarla, se cierre como se cierre. Al quitar el plugin, se cierra |
| `ctx.showBottom(nodo)` | Enseña algo en el panel inferior |
| `ctx.offer(servicio)` · `ctx.use(id)` | Ofrecer algo a otros plugins, y usar lo que ofrece otro. `use` devuelve `null` si no está |
| `ctx.installTools()` | Descarga los programas de `tools` que falten |
| `ctx.asset(nombre)` | Contenido de `assets/nombre`, en bytes |
| `ctx.module(nombre)` | Carga otro módulo ES del plugin cuando haga falta: `await ctx.module('grande.js')` |
| `ctx.worker(nombre)` | Arranca un `Worker` con un archivo del plugin, para no frenar el editor |

| `contribute` | Contenido |
| --- | --- |
| `panel` | `{ id, title, icon, el, badge, onShow }` |
| `extension` | Extensión de CodeMirror 6 para todos los documentos |
| `status` | `{ el, side: 'left' \| 'right' }` |
| `menu` | `() => elementos` de su submenú en Plugins |
| `editorMenu` · `fileMenu` | Botón derecho en el editor; en una pestaña o archivo (`ruta => elementos`) |
| `fileMark` | `(ruta, esCarpeta) => 'A' \| 'M' \| 'U' \| ''` para colorear el explorador |
| `compareWith` | `pestaña => [{ label, get }]`: otras versiones que comparar |
| `settings` | `() => nodo` que se muestra en su ficha |
| `viewer` | Vista de un tipo de documento: `{ id, label, match(pestaña), wide, create(caja, pestaña) }`. `create` devuelve `{ update(), destroy() }` |
| `opener` | Abre a su manera ciertos archivos: `{ label, match(ruta, { size, binary, head }), open(ruta) }` |
| `formatter` | `{ id, label, languages, format(texto, { lang, path, tabSize, insertSpaces }) }`. Aparece en «Dar formato» |
| `languages` | Lista de `LanguageDescription` de CodeMirror |
| `grammars` | Gramáticas de Tree-sitter: `{ Zig: { name, wasm(), query } }` |
| `servers` | Servidores de lenguaje (LSP): `{ id, name, languages, command, args, download() }` |
| `markdown` | `(raíz, pestaña) => {}`: retoca la vista previa de Markdown antes de mostrarla |
| `beforeSave` | `async (pestaña) => {}`: se ejecuta antes de guardar |

### Que no se note

El editor tiene que seguir igual de rápido con tu plugin puesto:

- `main.js` se lee al arrancar: que sea pequeño. Lo pesado, en otro archivo con `ctx.module()`.
- Lo que tarde más de unos milisegundos, en un `Worker` con `ctx.worker()`.
- En `ctx.on`, agrupa lo que hagas al escribir y no leas el documento entero en cada tecla.
- Para listas largas, dibuja solo las filas que se ven.

### Módulos

`__wetnotes('wetnotes')` da todo lo que WetNotes promete a los plugins: el editor (`app`), archivos y diálogos (`P`), menús, ventanas, programas externos, problemas del documento y más. La lista completa, con la forma de cada cosa y desde qué versión está, es [promesa.json](promesa.json).

Si tu plugin ejecuta algo que venga en la carpeta abierta (un programa de `node_modules`, un archivo de configuración que es código…), pregunta antes con `if (!await trustFor(ruta, 'por qué')) return;`. La pregunta sale una sola vez por carpeta, para todos los plugins.

Si publicas problemas con `publishProblems`, quítalos al irte: `ctx.onDispose(() => clearProblems('Mi analizador'))`.

La ventana no puede conectarse a internet con `fetch` ni con `WebSocket`, salvo a `ws://127.0.0.1`. Tampoco cargar scripts de fuera: lo que necesites, inclúyelo en el plugin.

Con un empaquetador, márcalo como externo y escribe `import { app, toast } from 'wetnotes'`.

Las bibliotecas que ya lleva la aplicación se piden igual, para no copiarlas: `dompurify`, `marked`, `@lezer/highlight` y, de CodeMirror, `@codemirror/state`, `view`, `language`, `merge`, `autocomplete`, `commands`, `lint` y `search`.

Necesita WetNotes 0.4.0: pon `"minApp": "0.4.0"`. Los plugins hechos para la 0.3, que piden módulos sueltos (`app`, `util`…), siguen funcionando, pero esos nombres no se amplían. La API de Lua es estable.
