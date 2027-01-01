-- Los textos, en español; con WetNotes en inglés se usa esta tabla.
local EN = {
  ["1 palabra"] = "1 word",
  [" palabras"] = " words",
  ["%d caracteres · %d min de lectura"] = "%d characters · %d min read",
  ["Contar la selección"] = "Count the selection",
  ["Selecciona antes el texto"] = "Select the text first",
  ["%d palabras y %d caracteres"] = "%d words and %d characters",
  ["Mostrar u ocultar en la barra de estado"] = "Show or hide in the status bar",
}
local function L(s) return wet.lang == "en" and EN[s] or s end

local function count(text)
  local words = 0
  for _ in text:gmatch("[%w\128-\255][%w\128-\255'’_%-]*") do words = words + 1 end
  return words, utf8.len(text) or #text
end

local function update()
  if not wet.store.get("on", true) then wet.status("") return end
  local words, chars = count(wet.editor.text())
  local minutes = math.max(1, math.floor(words / 220 + 0.5))
  wet.status(words == 1 and L("1 palabra") or words .. L(" palabras"), (L("%d caracteres · %d min de lectura")):format(chars, minutes))
end

wet.on("open", update)
wet.on("change", update)
update()

wet.command {
  id = "seleccion", title = L("Contar la selección"),
  run = function()
    local s = wet.editor.selection()
    if s == "" then wet.notify(L("Selecciona antes el texto")) return end
    local words, chars = count(s)
    wet.notify((L("%d palabras y %d caracteres")):format(words, chars))
  end,
}
wet.command {
  id = "mostrar", title = L("Mostrar u ocultar en la barra de estado"),
  run = function() wet.store.set("on", not wet.store.get("on", true)); update() end,
}
