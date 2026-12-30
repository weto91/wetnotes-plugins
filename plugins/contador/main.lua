local function count(text)
  local words = 0
  for _ in text:gmatch("[%w\128-\255][%w\128-\255'’_%-]*") do words = words + 1 end
  return words, utf8.len(text) or #text
end

local function update()
  if not wet.store.get("on", true) then wet.status("") return end
  local words, chars = count(wet.editor.text())
  local minutes = math.max(1, math.floor(words / 220 + 0.5))
  wet.status(words == 1 and "1 palabra" or words .. " palabras", ("%d caracteres · %d min de lectura"):format(chars, minutes))
end

wet.on("open", update)
wet.on("change", update)
update()

wet.command {
  id = "seleccion", title = "Contar la selección",
  run = function()
    local s = wet.editor.selection()
    if s == "" then wet.notify("Selecciona antes el texto") return end
    local words, chars = count(s)
    wet.notify(("%d palabras y %d caracteres"):format(words, chars))
  end,
}
wet.command {
  id = "mostrar", title = "Mostrar u ocultar en la barra de estado",
  run = function() wet.store.set("on", not wet.store.get("on", true)); update() end,
}
