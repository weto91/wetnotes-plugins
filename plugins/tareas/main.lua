local KINDS = { TODO = "#5b9cf5", FIXME = "#ef6b6b", HACK = "#f09a4a", BUG = "#ef6b6b", XXX = "#e9c046" }

local function find()
  local out = {}
  for n, line in ipairs(wet.editor.lines()) do
    -- Solo palabras enteras: ni «TODOS» ni «DEBUG».
    for before, word, after, rest in (" " .. line):gmatch("([^%w_])(%u+)([^%w_]?)([^\n]*)") do
      if KINDS[word] then
        out[#out + 1] = { line = n, kind = word, text = (after .. rest):gsub("^[%s:%-]+", ""):gsub("%s*%*/%s*$", ""):gsub("%s*%-%->%s*$", "") }
        break
      end
      local _ = before
    end
  end
  return out
end

wet.panel {
  title = "Tareas",
  render = function()
    local list, items = find(), {}
    if #list == 0 then return { "No hay TODO, FIXME, HACK ni BUG en este documento." } end
    items[1] = { type = "heading", text = #list == 1 and "1 tarea" or #list .. " tareas" }
    for _, t in ipairs(list) do
      items[#items + 1] = { type = "item", color = KINDS[t.kind], text = t.text ~= "" and t.text or t.kind, detail = tostring(t.line), run = function() wet.editor.goto_line(t.line) end }
    end
    return items
  end,
}

wet.command {
  id = "siguiente", title = "Ir a la tarea siguiente",
  run = function()
    local list, here = find(), wet.editor.cursor()
    if #list == 0 then wet.notify("No hay tareas en este documento") return end
    for _, t in ipairs(list) do
      if t.line > here then wet.editor.goto_line(t.line) return end
    end
    wet.editor.goto_line(list[1].line)
  end,
}
