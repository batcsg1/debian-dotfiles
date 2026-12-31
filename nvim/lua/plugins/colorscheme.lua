-- ROG Mech — tokyonight recoloured to match kitty / waybar / hyprland
-- Palette sourced from the two-kereru.jpg wallpaper (see dotfiles README.md)
local rog = {
  crust = "#0a0f0c",
  base = "#0f1511",
  mantle = "#141c17",
  surface0 = "#1b251f",
  surface1 = "#27342c",
  surface2 = "#3a4a40",
  overlay = "#5a6c61",
  comment = "#7d8f84",
  steel = "#9aabad",
  subtext = "#b5c4c4",
  text = "#e3e8e3",
  chrome = "#f7f9f5",

  accent = "#8cb88f",
  accent_hi = "#f7f9f5",
  accent_mid = "#5f8a68",
  accent_deep = "#7a4250",
  accent_sel = "#2c4433",

  -- errors and deletions stay red
  red = "#f2614f",

  volt = "#b6d4e6",
  volt_dim = "#8eaec5",
  volt_deep = "#26394a",

  -- muted support hues (same as kitty ANSI) so code stays readable
  amber = "#d9a94a",
  amber_hi = "#e8cb88",
  green = "#7fb04f",
  cyan = "#7fb8b5",
  blue = "#7ba3c4", -- types and git changes, kept apart from the greens
  rose = "#d48fa2",
}

return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
        comments = { italic = true },
      },
      on_colors = function(c)
        c.bg = rog.base
        c.bg_dark = rog.crust
        c.bg_float = rog.base
        c.bg_popup = rog.mantle
        c.bg_sidebar = rog.base
        c.bg_statusline = rog.mantle
        c.bg_highlight = rog.surface0
        c.bg_visual = rog.accent_sel
        c.bg_search = rog.volt_deep

        c.fg = rog.text
        c.fg_dark = rog.subtext
        c.fg_float = rog.text
        c.fg_sidebar = rog.subtext
        c.fg_gutter = rog.surface2
        c.comment = rog.comment
        c.dark3 = rog.overlay
        c.dark5 = rog.steel
        c.border = rog.surface1
        c.border_highlight = rog.accent_mid
        c.terminal_black = rog.surface2

        -- syntax: green for structure, sky for calls, slate for glue
        c.red = rog.accent
        c.red1 = rog.accent_mid
        c.magenta = rog.rose -- function / return keywords
        c.magenta2 = rog.accent
        c.purple = rog.accent_hi -- keywords
        c.blue = rog.volt -- functions
        c.blue0 = rog.volt_deep
        c.blue1 = rog.blue -- types
        c.blue2 = rog.cyan
        c.blue5 = rog.steel -- operators
        c.blue6 = rog.chrome
        c.blue7 = rog.surface1
        c.cyan = rog.cyan
        c.teal = rog.cyan
        c.green = rog.green -- strings
        c.green1 = rog.subtext -- properties
        c.green2 = "#31502f"
        c.orange = rog.amber -- constants / numbers
        c.yellow = rog.amber_hi -- parameters

        c.git = { add = rog.green, change = rog.blue, delete = rog.red, ignore = rog.overlay }
        c.diff = {
          add = "#1c3018",
          change = "#1c2f3d",
          delete = "#2c1512",
          text = "#35566e",
        }
        c.error = rog.red
        c.warning = rog.amber
        c.info = rog.volt
        c.hint = rog.steel
        c.todo = rog.volt
      end,
      on_highlights = function(hl)
        hl.Keyword = { fg = rog.accent_hi }
        hl.CursorLine = { bg = rog.surface0 }
        hl.CursorLineNr = { fg = rog.accent, bold = true }
        hl.LineNr = { fg = rog.surface2 }
        hl.Visual = { bg = rog.accent_sel }
        hl.Search = { bg = rog.volt_deep, fg = rog.chrome }
        hl.IncSearch = { bg = rog.accent, fg = rog.crust }
        hl.CurSearch = { bg = rog.volt, fg = rog.crust }
        hl.MatchParen = { fg = rog.accent, bold = true, underline = true }
        hl.WinSeparator = { fg = rog.surface2 }
        hl.FloatBorder = { fg = rog.accent_mid }
        hl.FloatTitle = { fg = rog.accent, bold = true }
        hl.Pmenu = { bg = rog.mantle, fg = rog.text }
        hl.PmenuSel = { bg = rog.accent_sel, fg = rog.chrome, bold = true }
        hl.PmenuSbar = { bg = rog.surface0 }
        hl.PmenuThumb = { bg = rog.accent_mid }
        hl.TabLineSel = { bg = rog.accent, fg = rog.crust, bold = true }
        hl.DiagnosticError = { fg = rog.red }
        hl.DiagnosticWarn = { fg = rog.amber }
        hl.DiagnosticInfo = { fg = rog.volt }
        hl.DiagnosticHint = { fg = rog.steel }

        -- brackets by depth (rainbow-delimiters.nvim, see rog-extras.lua)
        hl.RogDelim1 = { fg = rog.accent }
        hl.RogDelim2 = { fg = rog.steel }
        hl.RogDelim3 = { fg = rog.volt }
        hl.RogDelim4 = { fg = rog.accent_hi }
        hl.RogDelim5 = { fg = rog.subtext }
        hl.RogDelim6 = { fg = rog.volt_dim }

        -- indent guides (snacks.indent): fir shadow, plumage green for the current scope
        hl.RogIndent = { fg = rog.surface1 }
        hl.RogScope = { fg = rog.accent_mid }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "tokyonight-night" },
  },
  {
    -- mode colours: normal = green, insert = sky, visual = chrome
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local function mode(accent)
        return {
          a = { bg = accent, fg = rog.crust, gui = "bold" },
          b = { bg = rog.surface1, fg = accent },
          c = { bg = rog.mantle, fg = rog.subtext },
        }
      end
      opts.options = opts.options or {}
      opts.options.theme = {
        normal = mode(rog.accent),
        insert = mode(rog.volt),
        visual = mode(rog.text),
        replace = mode(rog.amber),
        command = mode(rog.accent_hi),
        terminal = mode(rog.volt_dim),
        inactive = {
          a = { bg = rog.mantle, fg = rog.overlay },
          b = { bg = rog.mantle, fg = rog.overlay },
          c = { bg = rog.mantle, fg = rog.overlay },
        },
      }
    end,
  },
}
