vim.opt_local.autoindent = true
vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4

vim.g.repl_opt = "ipython"
-- vim.g.repl_opt = "qtconsole"

vim.keymap.set("n", "<C-c><C-p>", function() require("repl").create_repl() end, { buf = 0 })
vim.keymap.set("n", "<C-c><C-c>", function() require("repl").send_repl_buffer() end, { buf = 0 })
vim.keymap.set("n", "<C-c><C-l>", function() require("repl").send_repl_line() end, { buf = 0 })
vim.keymap.set("n", "<C-c><C-v>", function() require("repl").send_repl_selection() end, { buf = 0 })

vim.keymap.set("x", "<C-c><C-c>", function()
  vim.cmd 'exe "normal \\<Esc>"'
  require("repl").send_repl_selection()
end, { buf = 0 })

vim.keymap.set("n", "<leader><C-p>",
  function()
    vim.cmd 'exe "normal vipj\\<Esc>"'
    require("repl").send_repl_selection()
  end, { buf = 0 })

local function get_split_direction()
  local width = vim.api.nvim_win_get_width(0)
  return width > 180 and 'right' or 'below'
end

vim.keymap.set("n", "<leader>cm", function()
  require("terminal").toggle_terminal({
    direction = get_split_direction(),
    cmd = "uv run analysis"
  })
end, { buf = 0 })


vim.keymap.set("n", "<leader>cs", "<cmd>PlotReplStart<CR>")
vim.keymap.set("n", "<leader>cl", "<cmd>PlotReplSendLine<CR>")
vim.keymap.set("n", "<leader>cb", "<cmd>PlotReplSendBuffer<CR>")
vim.keymap.set("x", "<leader>cc", "<cmd>PlotReplSendSelection<CR>")
vim.keymap.set("v", "<leader>cc", "<cmd>PlotReplSendSelection<CR>")
