Para el programa donde quieras y mira qué está pasando.

- **Puntos de interrupción:** clic a la izquierda de los números de línea. Con el botón derecho, que pare solo si se cumple algo, o que escriba en la consola sin parar.
- **Paso a paso**, pila de llamadas, variables que se despliegan y se pueden cambiar, y expresiones observadas.
- **Pasa el ratón** por una variable para ver su valor.
- **Consola** para evaluar lo que quieras con el programa parado.

| Lenguaje | Qué hace falta |
| --- | --- |
| Node (JavaScript y TypeScript) | Node. No se descarga nada |
| Python | Python 3. Usa el entorno virtual del proyecto e instala `debugpy` si falta |
| C, C++ y Rust | Se descarga CodeLLDB. En Rust, compila tu proyecto antes |
| C# | El SDK de .NET. Se descarga netcoredbg |
| Go | Go. Se descarga Delve |

También entiende las configuraciones de `.vscode/launch.json`.

`Ctrl+F5` depurar o continuar, `Ctrl+F9` punto, `Ctrl+F10` siguiente, `Ctrl+F11` entrar, `Ctrl+Shift+F11` salir, `Ctrl+Shift+F5` parar. Se cambian en Preferencias › Atajos.
