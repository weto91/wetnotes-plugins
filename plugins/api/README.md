Prueba APIs sin salir del editor. Se abre con **Ctrl+Alt+R**.

- **REST:** parámetros, cabeceras, autorización y cuerpo en JSON, formulario, XML, texto o archivo.
- **GraphQL:** lee el esquema del servidor y escribe consultas de ejemplo con un clic.
- **WebSocket:** con tus cabeceras y subprotocolos, y todos los mensajes en directo.
- **gRPC:** pregunta los métodos al servidor o los saca de tus `.proto`. También con varios mensajes o varias respuestas.
- **Colecciones, historial y entornos** con variables como `{{servidor}}`. Las secretas van al almacén de Windows y no se exportan.
- **curl:** pega una orden en la dirección para importarla, o copia la petición como curl, JavaScript o Python.

## Archivos .http

Escribe las peticiones junto a tu código y pulsa **Enviar** en cada una:

```
@servidor = https://api.ejemplo.com

### Crear usuario
POST {{servidor}}/usuarios
Content-Type: application/json

{ "nombre": "Ana" }
```
