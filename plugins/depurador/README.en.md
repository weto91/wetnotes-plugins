Stop the program wherever you want and see what's going on.

- **Breakpoints:** click to the left of the line numbers. With a right-click, make it stop only if something is true, or write to the console without stopping.
- **Step by step**, call stack, variables you can expand and change, and watched expressions.
- **Hover** over a variable to see its value.
- **Console** to evaluate anything while the program is stopped.

| Language | What you need |
| --- | --- |
| Node (JavaScript and TypeScript) | Node. Nothing is downloaded |
| Python | Python 3. It uses the project's virtual environment and installs `debugpy` if it's missing |
| C, C++ and Rust | CodeLLDB is downloaded. In Rust, compile your project first |
| C# | The .NET SDK. netcoredbg is downloaded |
| Go | Go. Delve is downloaded |

It also understands the configurations in `.vscode/launch.json`.

`Ctrl+F5` debug or continue, `Ctrl+F9` breakpoint, `Ctrl+F10` step over, `Ctrl+F11` step into, `Ctrl+Shift+F11` step out, `Ctrl+Shift+F5` stop. Change them in Preferences › Shortcuts.
