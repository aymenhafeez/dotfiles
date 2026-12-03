---@diagnostic disable: assign-type-mismatch
local opt = vim.opt

-- plugin build hooks (:h vim.pack-events)
local function pack_hooks(ev)
  local name = ev.data.spec.name
  local kind = ev.data.kind
  local path = ev.data.path

  if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
    if not ev.data.active then
      vim.cmd.packadd("nvim-treesitter")
      vim.cmd "TSUpdate"
    end
  end

  if name == "LuaSnip" and (kind == "install" or kind == "update") then
    vim.notify("Building LuaSnip jsregexp", vim.log.levels.INFO)
    local result = vim.system({ "make", "install_jsregexp" }, { cwd = path }):wait()
    if result.code ~= 0 then
      vim.notify("LuaSnip build failed: " .. (result.stderr or ""), vim.log.levels.WARN)
    end
  end

  if name == "telescope-fzf-native.nvim" and (kind == "install" or kind == "update") then
    vim.notify("Building fzf-native", vim.log.levels.INFO)
    local cmake = vim.system({
      "cmake", "-S.", "-Bbuild", "-DCMAKE_BUILD_TYPE=Release"
    }, { cwd = path }):wait()
    if cmake.code ~= 0 then
      vim.notify("fzf-native cmake failed: " .. (cmake.stderr or ""), vim.log.levels.WARN)
    end

    local build = vim.system({
      "cmake", "--build", "build", "--config", "Release", "--target", "install"
    }, { cwd = path }):wait()

    if build.code ~= 0 then
      vim.notify("fzf-native build failed: " .. (build.stderr or ""), vim.log.levels.WARN)
    end
  end
end

vim.api.nvim_create_autocmd("PackChanged", { callback = pack_hooks })

vim.schedule(function()
  vim.pack.add({
    "https://github.com/tpope/vim-dadbod",
    "https://github.com/kristijanhusak/vim-dadbod-ui",
    "https://github.com/tpope/vim-fugitive",
    "https://github.com/aymenhafeez/plotREPL",
  })

  vim.go.statusline = "%{%v:lua.require'statusline'.statusline()%}"
  -- vim.g.cmdline_pum = "bottom"

  -- vim.go.tabline = "%{%v:lua.require'tabline'.tabline()%}"
  vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  opt.clipboard = "unnamedplus"
end)

vim.cmd.packadd "nvim.undotree"
vim.cmd.packadd "nvim.difftool"
vim.cmd.colorscheme(vim.o.background == "dark" and "colourscheme" or "default-custom")
-- vim.cmd.colorscheme("default-custom")

vim.g.difftool_replace_diff_mode = true

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("vim._core.ui2").enable({
  enable = true,
  msg = {
    targets = "msg",
  },
})

opt.breakindent = true
opt.completeopt = { "menu", "menuone", "noinsert", "fuzzy" }
opt.confirm = true
opt.cpoptions:remove("_")
opt.equalalways = false
opt.expandtab = true
vim.opt.fillchars = {
  trunc = "…",
  fold = " ",
  foldopen = "",
  foldclose = "",
  foldinner = " ",
  foldsep = " ",
  eob = " ",
}
opt.foldlevelstart = 99
opt.foldmethod = "expr"
opt.foldtext = ""
vim.opt.guicursor = "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50"
opt.ignorecase = true
opt.inccommand = "split"
opt.list = true
opt.listchars:append("precedes:…,extends:…,trail:ꞏ")
opt.matchtime = 50
opt.mouse = "nvc"
-- opt.number = true
opt.pumheight = 12
opt.pummaxwidth = 50
opt.scrolloff = 8
opt.shada = "'100,<50,s10,:1000,/100,@100,h"
opt.sessionoptions:remove("blank")
opt.shiftwidth = 4
opt.showcmdloc = "statusline"
opt.shortmess:append("Ssc")
opt.showmatch = true
opt.smartcase = true
opt.smartindent = true
opt.spelllang = "en_gb"
opt.splitright = true
opt.swapfile = false
opt.tabstop = 4
opt.termguicolors = true
opt.undofile = true
opt.updatetime = 300
opt.wrap = false
opt.wildmode = "noselect:lastused,full"
opt.wildoptions = "fuzzy,tagfile"

vim.cmd [[

set guicursor=n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50
  \,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor
  \,sm:block-blinkwait175-blinkoff150-blinkon175

" :h restore-cursor
augroup RestoreCursor
  autocmd!
  autocmd BufReadPre * autocmd FileType <buffer> ++once
    \ let s:line = line("'\"")
    \ | if s:line >= 1 && s:line <= line("$") && &filetype !~# 'commit'
    \      && index(['xxd', 'gitrebase'], &filetype) == -1
    \      && !&diff
    \ |   execute "normal! g`\""
    \ | endif
augroup END

" :h vim.hl.on_yank()
autocmd TextYankPost * silent! lua vim.hl.on_yank {higroup='Visual', timeout=200}
]]

opt.cursorline = true
opt.cursorlineopt = "screenline"
local cursorline_group = vim.api.nvim_create_augroup("SetCursorline", { clear = true })
local function set_cursorline(event, value)
  vim.api.nvim_create_autocmd(event, {
    group = cursorline_group,
    callback = function()
      vim.wo.cursorline = value
    end
  })
end

set_cursorline({ "InsertLeave", "WinEnter" }, true)
set_cursorline({ "InsertEnter", "WinLeave" }, false)

-- vim.api.nvim_create_autocmd("CmdlineChanged", {
--   callback = function()
--     local t = vim.fn.getcmdtype()
--     if t == ":" or t == "/" or t == "?" then
--       vim.fn.wildtrigger()
--     end
--   end,
-- })
