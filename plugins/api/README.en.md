Try APIs without leaving the editor. It opens with **Ctrl+Alt+R**.

- **REST:** parameters, headers, authorization and body as JSON, form, XML, text or file.
- **GraphQL:** reads the server's schema and writes example queries with a click.
- **WebSocket:** with your headers and subprotocols, and every message live.
- **gRPC:** asks the server for its methods or takes them from your `.proto` files. Also with several messages or several responses.
- **Collections, history and environments** with variables like `{{server}}`. Secret ones go to the Windows credential store and are never exported.
- **curl:** paste a command into the address to import it, or copy the request as curl, JavaScript or Python.

## .http files

Write the requests next to your code and press **Send** on each one:

```
@server = https://api.example.com

### Create user
POST {{server}}/users
Content-Type: application/json

{ "name": "Ana" }
```
