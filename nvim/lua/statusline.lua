local modes = {
  ["n"] = "<N>",
  ["no"] = "<NOP>",
  ["v"] = "<V>",
  ["V"] = "<VL>",
  [""] = "<VB>",
  ["s"] = "<S>",
  ["S"] = "<SL>",
  [""] = "<SB>",
  ["i"] = "<I>",
  ["ic"] = "<IC>",
  ["ix"] = "<IC>",
  ["R"] = "<R>",
  ["Rv"] = "<VR>",
  ["c"] = "<C>",
  ["cv"] = "<VE>",
  ["ce"] = "<E>",
  ["r"] = "<H<CR>>",
  ["rm"] = "<M>",
  ["r?"] = "<C>",
  ["!"] = "<S>",
  ["t"] = "<T>",
  ["ntT"] = "<nT>",
}

local function show_mode()
  return modes[vim.fn.mode()] or " "
end

local function filename()
  if vim.bo.buftype == "help" then
    return "%t"
  end

  local name = vim.fn.expand "%:~:."
  if name == "" then
    return "[No name]"
  end

  if #name > 30 then
    name = "…" .. name:sub(-30)
  end

  return (name:gsub("%%", "%%%%"))
end

local function git_info()
  local head = vim.b.gitsigns_head
  if not head or head == "" then
    return ""
  end

  return " " .. vim.trim("Git:" .. head .. " " .. (vim.b.gitsigns_status or ""))
end

local function word_count()
  local wc = vim.fn.wordcount()
  if wc.words == 0 then
    return ""
  end

  if wc.visual_words and wc.visual_words > 0 then
    return "(Word count: " .. wc.visual_words .. "/" .. wc.words .. ") "
  end

  return "(Word count: " .. wc.words .. ") "
end

local function lsp_status()
  local ft = vim.bo.filetype:gsub("^%l", string.upper)
  if ft == "" then
    return ""
  else
    local clients = vim.lsp.get_clients { bufnr = 0 }

    local client_names = {}
    for _, client in ipairs(clients) do
      table.insert(client_names, client.name)
    end

    local lsp_client = table.concat(client_names, ",")

    if next(clients) ~= nil then
      return string.format(" %s/%s ", ft, lsp_client)
    else
      return string.format(" %s ", ft)
    end
  end
end

local writing_ft = { tex = true, markdown = true, text = true }

local function join(parts)
  return table.concat(vim.tbl_filter(function(s) return s ~= "" end, parts), "   ")
end

local function statusline()
  local active = vim.g.actual_curwin == tostring(vim.api.nvim_get_current_win())
  local mode = (vim.o.showmode or not active) and "" or show_mode()
  local wc = writing_ft[vim.bo.filetype] and word_count() or ""

  return join { filename() .. "%h%w%m%r  " .. mode, git_info() }
      .. "%<   " .. wc
      .. "%="
      .. join { "%S", lsp_status(), vim.diagnostic.status(), "%-14.(L%l C%c%V%) %P" }
end

return {
  statusline = statusline,
  winbar = statusline,
}
