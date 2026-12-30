# Plugins de WetNotes

Catálogo oficial de plugins para el editor WetNotes. La aplicación lee [`index.json`](index.json) y muestra estos plugins en **Plugins › Gestor de plugins** (`Ctrl+Shift+X`).

### Ver y editar

| | |
| --- | --- |
| [**Mermaid**](plugins/mermaid) | Dibuja los diagramas Mermaid de tus notas en Markdown y los archivos .mmd, con zoom y exportación. |
| [**SVG**](plugins/svg) | Vista de archivos SVG con zoom, cambio de colores, optimización y exportación a PNG. |
| [**Árbol JSON**](plugins/arbol) | JSON, JSON Lines y YAML como árbol desplegable, con búsqueda y edición, aunque el archivo ocupe cientos de megas. |
| [**Tabla CSV**](plugins/csv) | CSV y TSV como tabla: ordenar, filtrar por columna, editar celdas, resumir columnas y exportar. |
| [**Hexadecimal**](plugins/hex) | Ve y cambia cualquier archivo byte a byte, de cualquier tamaño, con búsqueda, inspector de valores y deshacer. |
| [**Tablas**](plugins/tablas) 🔒 | Alinea tablas de Markdown y convierte CSV en tabla, y al revés. |

### Convertir y descifrar

| | |
| --- | --- |
| [**Convertir formatos**](plugins/convertir) | Pasa datos entre JSON, YAML, TOML, XML, CSV, .env y propiedades, detectando el formato de partida. |
| [**Decodificador**](plugins/decodificador) | Reconoce y traduce al momento Base64, URL, JWT, hexadecimal, fechas Unix, escapes y más. También codifica y calcula hashes. |

### Programar

| | |
| --- | --- |
| [**Git**](plugins/git) | Panel de cambios, grafo de ramas interactivo, autoría en línea, bloques cambiados, reordenar commits y conflictos sin salir del editor. |
| [**Pull requests**](plugins/pull-requests) | Lista, revisa, comenta, aprueba, une y crea pull requests de GitHub sin salir del editor. |
| [**Lenguajes**](plugins/lenguajes) | Instala con un clic servidores, formateadores y analizadores para más de 25 lenguajes: Prettier, Ruff, clangd, rust-analyzer, ShellCheck… |
| [**Más gramáticas**](plugins/gramaticas) | Colores precisos y selección por funciones para Dart, Elixir, Zig, Solidity, OCaml y Objective-C. |
| [**Depurador**](plugins/depurador) | Puntos de interrupción, paso a paso, variables y consola para Node, Python, C, C++, Rust, C# y Go. |
| [**Tareas**](plugins/tareas) 🔒 | Reúne los TODO, FIXME, HACK y BUG del documento en un panel. Clic para ir a cada uno. |

### Redes y servidores

| | |
| --- | --- |
| [**Cliente de APIs**](plugins/api) | Prueba APIs REST, GraphQL, WebSocket y gRPC con colecciones, entornos e historial. También ejecuta archivos .http. |
| [**Servidores remotos**](plugins/remoto) | Explora y edita archivos por SFTP, FTP, FTPS y en buckets S3. Al guardar, se suben solos. |
| [**Docker y Kubernetes**](plugins/contenedores) | Contenedores, imágenes, pods y despliegues en el lateral: registros en directo, órdenes, consumo y edición de manifiestos. |
| [**Registros**](plugins/registros) 🔒 | Panel para leer logs: cuenta errores y avisos, los filtra y salta a cada línea. |

### Escribir

| | |
| --- | --- |
| [**Ortografía**](plugins/ortografia) | Corrige español e inglés sin conexión mientras escribes, también en los comentarios del código. Gramática con LanguageTool, si quieres. |
| [**Notas enlazadas**](plugins/notas) | Enlaces [[así]] entre tus notas en Markdown, con menciones, etiquetas, notas del día, mapa y estadísticas de lectura. |
| [**Asistente de IA**](plugins/ia) | Chat, cambios en el código y autocompletado con el modelo que elijas: Ollama, llama.cpp o LM Studio en tu equipo, o cualquier API. |
| [**Contador de palabras**](plugins/contador) 🔒 | Palabras, caracteres y tiempo de lectura en la barra de estado, del documento o de la selección. |
| [**Insertar**](plugins/insertar) 🔒 | Inserta identificadores UUID, fechas en varios formatos y texto de relleno en el cursor. |

🔒 Aislado: solo alcanza el documento abierto. Los demás tienen acceso completo, y WetNotes lo avisa al instalarlos.

![Historial de Git con sus ramas](capturas/git/2.webp)

## Instalar

- **Desde el catálogo**: abre el gestor, busca, marca uno o varios y pulsa *Instalar*. Cada archivo se comprueba con su huella SHA-256 antes de instalarse.
- Cada plugin enseña en el gestor varias capturas de cómo funciona. Están en [`capturas/`](capturas).
- **Desde un ZIP**: *Plugins › Instalar desde un ZIP…*. El ZIP debe tener la estructura de la guía.

WetNotes comprueba si hay versiones nuevas dos veces al día como máximo. Se puede desactivar en Preferencias.

## Crear un plugin

La guía completa está en **[docs/crear-un-plugin.md](docs/crear-un-plugin.md)**: estructura de la carpeta y del ZIP, `plugin.json`, API de Lua y API de JavaScript.

Lo mínimo son dos archivos:

```
mi-plugin/
├── plugin.json
└── main.lua
```

## Publicar en este catálogo

1. Crea `plugins/<id>/` con tu plugin.
2. Ejecuta `node tools/index.mjs`. Comprueba los plugins y actualiza `index.json`.
3. Abre un pull request con los dos cambios.

Para una versión nueva, sube `version` en `plugin.json` y repite el paso 2. Quien lo tenga instalado verá la actualización.

`node tools/index.mjs --zip` crea además `dist/<id>.zip` con cada plugin, listo para compartir.

## El puente

Los plugins que hablan con otros equipos (APIs, servidores remotos, contenedores, pull requests, IA y depurador) usan un programa auxiliar pequeño, `puente`. WetNotes lo descarga al instalar el primero de ellos, desde las [publicaciones de este repositorio](https://github.com/weto91/wetnotes-plugins/releases), y comprueba su huella. Las contraseñas y claves se guardan en el almacén de credenciales de Windows, nunca en los ajustes.

## Licencia

[MIT con autoría a la vista](LICENSE), la misma que WetNotes: úsalo, cámbialo y compártelo para lo que quieras, también para venderlo. Si lo metes, entero o en parte, en otra aplicación, esa aplicación tiene que enseñar mi nombre, **Álvaro Rubio Adán**, y un enlace a este repositorio.

Los plugins de otras personas conservan la suya: si publicas uno aquí, di cuál es en su carpeta. Las licencias de las bibliotecas que llevan dentro los plugins y el puente están en [THIRD-PARTY.txt](THIRD-PARTY.txt).
