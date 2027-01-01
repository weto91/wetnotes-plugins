local EN = {
  ["Tareas"] = "Tasks", ["Añadir esta línea"] = "Add this line", ["Añadir la selección"] = "Add the selection",
  ["Añadir a Tareas"] = "Add to Tasks", ["Añadidas por ti"] = "Added by you", ["En el texto"] = "In the text",
  ["Aquí salen los TODO, FIXME, HACK y BUG del documento. También puedes añadir una línea o una selección: el documento no cambia."] = "The TODO, FIXME, HACK and BUG notes in the document show up here. You can also add a line or a selection: the document does not change.",
  ["Ir a la tarea siguiente"] = "Go to the next task", ["No hay tareas en este documento"] = "There are no tasks in this document",
  ["Esta línea está vacía"] = "This line is empty", ["Selecciona antes un texto"] = "Select some text first", ["Ya está en la lista"] = "It is already on the list",
  ["Quitar todas las que has añadido"] = "Remove all the ones you added",
}
local function t(s) return wet.lang == "en" and EN[s] or s end
local KINDS = { TODO = "#5b9cf5", FIXME = "#ef6b6b", HACK = "#f09a4a", BUG = "#ef6b6b", XXX = "#e9c046" }
local trim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

-- ---------- Las que están escritas en el texto ----------

local function written(lines)
  local out = {}
  for n, line in ipairs(lines) do
    -- Solo palabras enteras: ni «TODOS» ni «DEBUG».
    for _, word, after, rest in (" " .. line):gmatch("([^%w_])(%u+)([^%w_]?)([^\n]*)") do
      if KINDS[word] then
        out[#out + 1] = { line = n, kind = word, text = (after .. rest):gsub("^[%s:%-]+", ""):gsub("%s*%*/%s*$", ""):gsub("%s*%-%->%s*$", "") }
        break
      end
    end
  end
  return out
end

-- ---------- Las añadidas a mano: se guardan aquí, no en el documento ----------

local function key() return wet.editor.path() or "sin guardar: " .. wet.editor.name() end
local function own() return wet.store.get("tareas", {})[key()] or {} end
local function keep(list)
  local all = wet.store.get("tareas", {})
  all[key()] = #list > 0 and list or nil
  wet.store.set("tareas", all)
end

local counts = {}
-- Cada tarea recuerda el contenido de su línea, para seguirla cuando el texto se mueve.
local function follow(lines)
  local list, moved = own(), false
  local before = counts[key()]
  counts[key()] = #lines
  for _, it in ipairs(list) do
    if lines[it.line] ~= it.content then
      local at
      for d = 1, #lines do
        if lines[it.line - d] == it.content then at = it.line - d break end
        if lines[it.line + d] == it.content then at = it.line + d break end
      end
      if at then it.line = at; moved = true
      elseif before == #lines and trim(lines[it.line] or "") ~= "" then
        -- Las mismas líneas que antes: se ha escrito en esta.
        if it.text == trim(it.content) then it.text = trim(lines[it.line]) end
        it.content = lines[it.line]
        moved = true
      end
    end
  end
  if moved then keep(list) end
  return list
end

local function add(line, text)
  local lines = wet.editor.lines()
  local list = follow(lines)
  for _, it in ipairs(list) do if it.line == line and it.text == text then wet.notify(t("Ya está en la lista")) return end end
  list[#list + 1] = { line = line, text = text, content = lines[line] }
  table.sort(list, function(a, b) return a.line < b.line end)
  keep(list)
  wet.refresh()
end
local function add_line()
  local line = wet.editor.cursor()
  local text = trim(wet.editor.lines()[line] or "")
  if text == "" then wet.notify(t("Esta línea está vacía")) return end
  add(line, text)
end
local function add_selection()
  local text = trim(wet.editor.selection()):gsub("%s*\n%s*", " ")
  if text == "" then wet.notify(t("Selecciona antes un texto")) return end
  local cut = utf8.offset(text, 201)
  add(wet.editor.selected_lines(), cut and text:sub(1, cut - 1) .. "…" or text)
end
local function remove(it)
  local list = {}
  for _, x in ipairs(own()) do if x.line ~= it.line or x.text ~= it.text then list[#list + 1] = x end end
  keep(list)
  wet.refresh()
end

local function all()
  local lines = wet.editor.lines()
  return follow(lines), written(lines)
end
local function go(it) return function() wet.editor.goto_line(it.line) end end

wet.panel {
  title = t("Tareas"),
  render = function()
    local mine, text = all()
    local out = { { type = "button", text = t("Añadir esta línea"), run = add_line }, { type = "button", text = t("Añadir la selección"), run = add_selection } }
    local function put(x) out[#out + 1] = x end
    if #mine + #text == 0 then put(t("Aquí salen los TODO, FIXME, HACK y BUG del documento. También puedes añadir una línea o una selección: el documento no cambia.")) return out end
    if #mine > 0 then
      put { type = "heading", text = ("%s (%d)"):format(t("Añadidas por ti"), #mine) }
      for _, it in ipairs(mine) do put { type = "item", color = "#9b7bf0", text = it.text, detail = tostring(it.line), run = go(it), remove = function() remove(it) end } end
    end
    if #text > 0 then
      put { type = "heading", text = ("%s (%d)"):format(t("En el texto"), #text) }
      for _, it in ipairs(text) do put { type = "item", color = KINDS[it.kind], text = it.text ~= "" and it.text or it.kind, detail = tostring(it.line), run = go(it) } end
    end
    return out
  end,
}

-- Al guardar un documento nuevo pasa a tener ruta: sus tareas se van con él.
local last = key()
wet.on("open", function() last = key() end)
wet.on("save", function()
  local now, saved = key(), wet.store.get("tareas", {})
  if now ~= last and last:find("^sin guardar: ") and saved[last] and not saved[now] then
    saved[now], saved[last] = saved[last], nil
    wet.store.set("tareas", saved)
    wet.refresh()
  end
  last = now
end)

wet.command { id = "anadir", title = t("Añadir a Tareas"), menu = true, run = function() if trim(wet.editor.selection()) ~= "" then add_selection() else add_line() end end }
wet.command { id = "vaciar", title = t("Quitar todas las que has añadido"), run = function() keep({}); wet.refresh() end }
wet.command {
  id = "siguiente", title = t("Ir a la tarea siguiente"),
  run = function()
    local list, text = all()
    local here, best, first = wet.editor.cursor(), nil, nil
    for _, group in ipairs({ list, text }) do
      for _, it in ipairs(group) do
        if it.line > here and (not best or it.line < best) then best = it.line end
        if not first or it.line < first then first = it.line end
      end
    end
    if not first then wet.notify(t("No hay tareas en este documento")) return end
    wet.editor.goto_line(best or first)
  end,
}
