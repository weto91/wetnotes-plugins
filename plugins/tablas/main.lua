-- Los textos, en español; con WetNotes en inglés se usa esta tabla.
local EN = {
  ["Alinear la tabla de Markdown"] = "Align the Markdown table",
  ["Pon el cursor dentro de una tabla"] = "Put the cursor inside a table",
  ["Convertir el CSV seleccionado en tabla"] = "Convert the selected CSV into a table",
  ["Selecciona antes las líneas del CSV"] = "Select the CSV lines first",
  ["No hay datos en la selección"] = "There is no data in the selection",
  ["Copiar la tabla como CSV"] = "Copy the table as CSV",
  ["Tabla copiada como CSV"] = "Table copied as CSV",
}
local function L(s) return wet.lang == "en" and EN[s] or s end

local function width(s) return utf8.len(s) or #s end
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

-- CSV con comillas y saltos de línea dentro de ellas (RFC 4180).
local function parse_csv(text, sep)
  local rows, row, cell, quoted, i = {}, {}, {}, false, 1
  local function end_cell() row[#row + 1] = table.concat(cell); cell = {} end
  local function end_row() end_cell(); if #row > 1 or row[1] ~= "" then rows[#rows + 1] = row end; row = {} end
  while i <= #text do
    local c = text:sub(i, i)
    if quoted then
      if c == '"' and text:sub(i + 1, i + 1) == '"' then cell[#cell + 1] = '"'; i = i + 1
      elseif c == '"' then quoted = false
      else cell[#cell + 1] = c end
    elseif c == '"' and #cell == 0 then quoted = true
    elseif c == sep then end_cell()
    elseif c == "\n" then end_row()
    else cell[#cell + 1] = c end
    i = i + 1
  end
  end_row()
  return rows
end

local function separator(text)
  local first, best, most = text:match("[^\n]*"), ",", 0
  for _, s in ipairs({ ",", ";", "\t", "|" }) do
    local n = 0
    for c in first:gmatch(".") do if c == s then n = n + 1 end end
    if n > most then best, most = s, n end
  end
  return best
end

local function parse_md(text)
  local rows, align = {}, {}
  for line in (text .. "\n"):gmatch("(.-)\n") do
    if line:find("|", 1, true) then
      local cells, cell = {}, ""
      local body = trim(line):gsub("^|", ""):gsub("|$", "")
      local k = 1
      while k <= #body do
        local c = body:sub(k, k)
        if c == "\\" then cell = cell .. body:sub(k, k + 1); k = k + 1
        elseif c == "|" then cells[#cells + 1] = trim(cell); cell = ""
        else cell = cell .. c end
        k = k + 1
      end
      cells[#cells + 1] = trim(cell)
      local rule = #rows == 1 and next(align) == nil
      for _, v in ipairs(cells) do if not v:match("^:?%-+:?$") then rule = false end end
      if rule then
        for i, v in ipairs(cells) do align[i] = (v:sub(1, 1) == ":" and "l" or "") .. (v:sub(-1) == ":" and "r" or "") end
      else rows[#rows + 1] = cells end
    end
  end
  return rows, align
end

local function render(rows, align)
  local cols, w = 0, {}
  for _, r in ipairs(rows) do cols = math.max(cols, #r) end
  for c = 1, cols do
    w[c] = 3
    for _, r in ipairs(rows) do w[c] = math.max(w[c], width(r[c] or "")) end
  end
  local out = {}
  local function add(r)
    local line = {}
    for c = 1, cols do
      local v, a = r[c] or "", align[c] or ""
      local space = w[c] - width(v)
      local left = a == "r" and space or a == "lr" and space // 2 or 0
      line[c] = (" "):rep(left) .. v .. (" "):rep(space - left)
    end
    out[#out + 1] = "| " .. table.concat(line, " | ") .. " |"
  end
  add(rows[1])
  local rule = {}
  for c = 1, cols do
    local a = align[c] or ""
    rule[c] = (a:find("l") and ":" or "-") .. ("-"):rep(w[c] - 2) .. (a:find("r") and ":" or "-")
  end
  out[#out + 1] = "| " .. table.concat(rule, " | ") .. " |"
  for i = 2, #rows do add(rows[i]) end
  return table.concat(out, "\n")
end

-- La tabla seleccionada o, sin selección, la que rodea al cursor.
local function table_at_cursor()
  local sel = wet.editor.selection()
  if sel ~= "" then return sel, function(t) wet.editor.replace(t) end end
  local lines, n = wet.editor.lines(), wet.editor.cursor()
  local function is(i) return lines[i] and lines[i]:find("|", 1, true) end
  if not is(n) then return nil end
  local a, b = n, n
  while is(a - 1) do a = a - 1 end
  while is(b + 1) do b = b + 1 end
  return table.concat(lines, "\n", a, b), function(t) wet.editor.replace_lines(a, b, t) end
end

wet.command {
  id = "alinear", title = L("Alinear la tabla de Markdown"),
  run = function()
    local text, put = table_at_cursor()
    local rows, align = parse_md(text or "")
    if #rows == 0 then wet.notify(L("Pon el cursor dentro de una tabla")) return end
    put(render(rows, align))
  end,
}
wet.command {
  id = "desde-csv", title = L("Convertir el CSV seleccionado en tabla"),
  run = function()
    local sel = wet.editor.selection()
    if sel == "" then wet.notify(L("Selecciona antes las líneas del CSV")) return end
    local rows = parse_csv(sel, separator(sel))
    if #rows == 0 then wet.notify(L("No hay datos en la selección")) return end
    for _, r in ipairs(rows) do for i, v in ipairs(r) do r[i] = trim(v):gsub("|", "\\|"):gsub("\n", "<br>") end end
    wet.editor.replace(render(rows, {}))
  end,
}
wet.command {
  id = "a-csv", title = L("Copiar la tabla como CSV"),
  run = function()
    local rows = parse_md(table_at_cursor() or "")
    if #rows == 0 then wet.notify(L("Pon el cursor dentro de una tabla")) return end
    for i, r in ipairs(rows) do
      for k, v in ipairs(r) do
        v = v:gsub("\\|", "|"):gsub("<br>", "\n")
        r[k] = v:find('[",\n]') and '"' .. v:gsub('"', '""') .. '"' or v
      end
      rows[i] = table.concat(r, ",")
    end
    wet.copy(table.concat(rows, "\n"))
    wet.notify(L("Tabla copiada como CSV"), "ok")
  end,
}
