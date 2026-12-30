# Plugins de WetNotes

Catálogo oficial de plugins para el editor WetNotes. La aplicación lee [`index.json`](index.json) y muestra estos plugins en **Plugins › Gestor de plugins** (`Ctrl+Shift+X`).

| Plugin | Qué hace | Tipo |
| --- | --- | --- |
| [Git](plugins/git) | Panel de cambios, historial con grafo, autoría, ramas y conflictos | Acceso completo |
| [Tareas](plugins/tareas) | Lista de TODO, FIXME, HACK y BUG | Aislado |
| [Registros](plugins/registros) | Errores y avisos de un log, con filtro | Aislado |
| [Tablas](plugins/tablas) | Alinea tablas de Markdown y convierte CSV | Aislado |
| [Insertar](plugins/insertar) | UUID, fechas y texto de relleno | Aislado |
| [Contador de palabras](plugins/contador) | Palabras y tiempo de lectura | Aislado |

## Instalar

- **Desde el catálogo**: abre el gestor, busca, marca uno o varios y pulsa *Instalar*. Cada archivo se comprueba con su huella SHA-256 antes de instalarse.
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
