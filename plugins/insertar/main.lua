local insert = wet.editor.replace

local function uuid()
  return (("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"):gsub("[xy]", function(c)
    return ("%x"):format(c == "x" and math.random(0, 15) or math.random(8, 11))
  end))
end

wet.command { id = "uuid", title = "Insertar un UUID", run = function() insert(uuid()) end }
wet.command {
  id = "uuids", title = "Insertar varios UUID…",
  run = function()
    wet.ask("Insertar varios UUID", "Cuántos", "10", function(v)
      local n = math.tointeger(tonumber(v))
      if not n or n < 1 or n > 10000 then wet.notify("Escribe un número entre 1 y 10000", "error") return end
      local out = {}
      for i = 1, n do out[i] = uuid() end
      insert(table.concat(out, "\n"))
    end)
  end,
}

local FORMATS = { "%Y-%m-%d", "%Y-%m-%d %H:%M:%S", "!%Y-%m-%dT%H:%M:%SZ", "%d/%m/%Y", "%d/%m/%Y %H:%M", "%H:%M:%S", "%Y%m%d_%H%M%S" }
wet.command {
  id = "fecha", title = "Insertar fecha…",
  run = function()
    local now, items = os.time(), {}
    for i, f in ipairs(FORMATS) do items[i] = os.date(f, now) end
    items[#items + 1] = tostring(now)
    wet.pick("Formato de fecha", items, function(i) insert(items[i]) end)
  end,
}

local LOREM = {
  "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
  "Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.",
  "Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.",
  "Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.",
}
wet.command {
  id = "lorem", title = "Insertar texto de relleno…",
  run = function()
    wet.ask("Texto de relleno", "Párrafos", "3", function(v)
      local n = math.tointeger(tonumber(v))
      if not n or n < 1 or n > 200 then wet.notify("Escribe un número entre 1 y 200", "error") return end
      local out = {}
      for i = 1, n do
        local p = {}
        for k = 0, 2 do p[#p + 1] = LOREM[(i + k - 1) % #LOREM + 1] end
        out[i] = table.concat(p, " ")
      end
      insert(table.concat(out, "\n\n"))
    end)
  end,
}
