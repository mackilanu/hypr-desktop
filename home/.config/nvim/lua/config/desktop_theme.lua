local M = {}
local uv = vim.uv or vim.loop
local config = vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")
local palette_path = config .. "/quickshell/mint/palette.json"

local function read_json(path)
  local ok, data = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
  end)
  return ok and data or nil
end

function M.colors(c)
  local p = read_json(palette_path)
  if not p then return end
  local state = read_json(vim.env.HOME .. "/.local/state/desktop-theme/current.json")
  local source = state and type(state.theme) == "string" and state.theme:match("^[%w_-]+$")
      and read_json(config .. "/desktop-themes/" .. state.theme .. "/theme.json") or nil
  local a = source and source.terminal_palette
  if not a or #a ~= 16 then return end
  local roles = {
    bg=p.terminal, bg_dark=p.panel, bg_dark1=p.background, bg_highlight=p.surface,
    bg_popup=p.panel, bg_statusline=p.background, bg_sidebar=p.panel, bg_float=p.panel,
    bg_visual=p.selection, bg_search=p.selection, border=p.border, border_highlight=p.accent,
    fg=p.text, fg_dark=p.muted, fg_gutter=p.dim, fg_sidebar=p.muted, fg_float=p.text,
    comment=p.muted, dark3=p.dim, dark5=p.muted, black=a[1], terminal_black=a[9],
    blue=p.accent, blue0=a[5], blue1=a[7], blue2=a[7], blue5=a[15], blue6=a[15], blue7=p.selection,
    cyan=a[7], green=a[3], green1=a[3], green2=a[3], magenta=p.violet, magenta2=a[6],
    orange=a[4], purple=p.violet, red=a[2], red1=a[2], teal=a[7], yellow=a[4],
    error=a[2], warning=a[4], info=p.accent, hint=a[7], todo=p.violet,
  }
  for key, value in pairs(roles) do c[key] = value end
  c.git = { add=a[3], change=a[5], delete=a[2], ignore=p.dim }
  local blend = require("tokyonight.util").blend
  c.diff = { add=blend(a[3], 0.15, p.terminal), delete=blend(a[2], 0.15, p.terminal),
    change=blend(a[5], 0.15, p.terminal), text=blend(a[5], 0.3, p.terminal) }
  c.rainbow = {a[5],a[4],a[3],a[7],a[6],p.violet,a[4],a[2]}
  local names = {"black","red","green","yellow","blue","magenta","cyan","white"}
  for i, name in ipairs(names) do c.terminal[name] = a[i]; c.terminal[name .. "_bright"] = a[i+8] end
  vim.g.desktop_theme = state and state.theme or "desktop"
end

function M.refresh()
  local data = read_json(palette_path)
  if not data then return end
  local signature = vim.json.encode(data)
  if signature == M.signature then return end
  M.signature = signature
  vim.cmd.colorscheme("tokyonight")
  package.loaded["lualine.themes.tokyonight"] = nil
  if package.loaded.lualine then require("lualine").setup({options={theme="tokyonight"}}) end
end

function M.setup()
  vim.cmd.colorscheme("tokyonight")
  local data = read_json(palette_path)
  M.signature = data and vim.json.encode(data) or nil
  if M.watcher then return end
  M.watcher = uv.new_fs_event()
  -- Watch the directory: palette updates replace the file atomically.
  M.watcher:start(config .. "/quickshell/mint", {}, vim.schedule_wrap(function(err, name)
    if not err and (not name or name == "palette.json") then M.refresh() end
  end))
  local group = vim.api.nvim_create_augroup("DesktopTheme", {clear=true})
  vim.api.nvim_create_autocmd("FocusGained", {group=group, callback=M.refresh})
  vim.api.nvim_create_autocmd("VimLeavePre", {group=group, callback=function()
    if M.watcher then M.watcher:stop(); M.watcher:close(); M.watcher=nil end
  end})
end
return M
