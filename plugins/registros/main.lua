-- Los textos, en español; con WetNotes en inglés se usa esta tabla.
local EN = {
  ["Errores"] = "Errors",
  ["Avisos"] = "Warnings",
  ["Registros"] = "Logs",
  ["Filtrar por texto"] = "Filter by text",
  ["No hay errores ni avisos en este documento."] = "There are no errors or warnings in this document.",
  ["Nada coincide con el filtro."] = "Nothing matches the filter.",
  ["…y %d más"] = "…and %d more",
  ["Resaltar errores y avisos"] = "Highlight errors and warnings",
  ["1 línea resaltada"] = "1 line highlighted",
  [" líneas resaltadas"] = " lines highlighted",
  ["Quitar el resaltado"] = "Clear the highlighting",
  ["Copiar errores y avisos a otra pestaña"] = "Copy errors and warnings to another tab",
  ["No hay errores ni avisos en este documento"] = "There are no errors or warnings in this document",
  ["Errores de "] = "Errors in ",
}
local function L(s) return wet.lang == "en" and EN[s] or s end

local LEVELS = {
  { name = L("Errores"), color = "#ef6b6b", words = { "error", "fatal", "critical", "severe", "exception", "err" } },
  { name = L("Avisos"), color = "#e9c046", words = { "warn", "warning" } },
}
local MAX = 300
local filter = ""

local function level_of(line)
  local low = line:lower()
  for i, level in ipairs(LEVELS) do
    for _, w in ipairs(level.words) do
      if low:find("%f[%w]" .. w .. "%f[%W]") then return i end
    end
  end
  -- NullPointerException, ValueError…
  if line:find("%w+Exception%f[%W]") or line:find("%w+Error%f[%W]") then return 1 end
end

local function find()
  local found, total = { {}, {} }, 0
  local want = filter:lower()
  for n, line in ipairs(wet.editor.lines()) do
    local l = level_of(line)
    if l and (want == "" or line:lower():find(want, 1, true)) then
      found[l][#found[l] + 1] = { line = n, text = line }
      total = total + 1
    end
  end
  return found, total
end

wet.panel {
  title = L("Registros"),
  render = function()
    local found, total = find()
    local out = { { type = "input", placeholder = L("Filtrar por texto"), value = filter, change = function(v) filter = v; wet.refresh() end } }
    if total == 0 then out[2] = filter == "" and L("No hay errores ni avisos en este documento.") or L("Nada coincide con el filtro.") return out end
    for i, level in ipairs(LEVELS) do
      if #found[i] > 0 then
        out[#out + 1] = { type = "heading", text = ("%s (%d)"):format(level.name, #found[i]) }
        for k = 1, math.min(MAX, #found[i]) do
          local f = found[i][k]
          out[#out + 1] = { type = "item", color = level.color, text = f.text:gsub("^%s+", ""):sub(1, 200), detail = tostring(f.line), run = function() wet.editor.goto_line(f.line) end }
        end
        if #found[i] > MAX then out[#out + 1] = (L("…y %d más")):format(#found[i] - MAX) end
      end
    end
    return out
  end,
}

wet.command {
  id = "resaltar", title = L("Resaltar errores y avisos"),
  run = function()
    local found, total = find()
    local marks = {}
    for i, level in ipairs(LEVELS) do
      for _, f in ipairs(found[i]) do marks[#marks + 1] = { line = f.line, color = level.color } end
    end
    wet.editor.highlight(marks)
    wet.notify(total == 1 and L("1 línea resaltada") or total .. L(" líneas resaltadas"))
  end,
}
wet.command { id = "quitar", title = L("Quitar el resaltado"), run = function() wet.editor.highlight({}) end }

wet.command {
  id = "extraer", title = L("Copiar errores y avisos a otra pestaña"),
  run = function()
    local found, total = find()
    if total == 0 then wet.notify(L("No hay errores ni avisos en este documento")) return end
    local all = {}
    for i = 1, #LEVELS do for _, f in ipairs(found[i]) do all[#all + 1] = f end end
    table.sort(all, function(a, b) return a.line < b.line end)
    for i, f in ipairs(all) do all[i] = f.line .. ": " .. f.text end
    wet.open(table.concat(all, "\n"), L("Errores de ") .. wet.editor.name())
  end,
}
