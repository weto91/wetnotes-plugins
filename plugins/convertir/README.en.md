Converts between JSON, YAML, TOML, XML, CSV, JSON Lines and `.env`. The starting format is detected on its own.

- With text selected, it changes the selection. Without a selection, it opens the result in another tab.
- It's in **Plugins › Convert formats**, in the right-click menu and in the command palette.
- When converting to CSV, nested objects become columns like `customer.name`.

Comments are lost when converting, because not every format supports them.
