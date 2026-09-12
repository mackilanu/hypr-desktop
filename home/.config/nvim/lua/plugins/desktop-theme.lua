return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      cache = false,
      on_colors = function(colors) require("config.desktop_theme").colors(colors) end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = function() require("config.desktop_theme").setup() end },
  },
}
