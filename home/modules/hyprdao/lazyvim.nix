{ pkgs, lazyvim-nix, ... }:
{
  imports = [
    lazyvim-nix.homeManagerModules.default
  ];

  programs.lazyvim = {
    enable = true;
    installCoreDependencies = true;

    extraPackages = with pkgs; [
      nodejs
      python3
    ];

    # Hyprdao colorscheme
    plugins.colorscheme = ''
      return {
        "folke/tokyonight.nvim",
        priority = 1000,

        opts = {
          transparent = true,
          style = "night",

          styles = {
            sidebars = "transparent",
            floats = "transparent",
          },

          on_colors = function(c)
            c.bg = "#030507"
            c.bg_dark = "#030507"
            c.bg_float = "#090D12"
            c.bg_sidebar = "#090D12"

            c.fg = "#F2F4F6"
            c.fg_dark = "#9AA6B2"

            c.blue = "#4A7FB5"
            c.cyan = "#A9C8E4"
            c.green = "#4A7FB5"
            c.magenta = "#9FC3E8"
            c.purple = "#315B86"
            c.red = "#9FC3E8"
            c.orange = "#A9C8E4"
            c.yellow = "#A9C8E4"

            c.comment = "#9AA6B2"
            c.border = "#315B86"
          end,

          on_highlights = function(hl, c)
            -- Core UI
            hl.Normal       = { fg = "#F2F4F6", bg = "#030507" }
            hl.NormalFloat  = { fg = "#F2F4F6", bg = "#090D12" }
            hl.FloatBorder  = { fg = "#4A7FB5", bg = "#090D12" }

            hl.WinSeparator = { fg = "#315B86" }
            hl.VertSplit    = { fg = "#315B86" }

            hl.CursorLine = {
              bg = "#090D12",
            }

            hl.CursorLineNr = {
              fg = "#9FC3E8",
              bold = true,
            }

            hl.LineNr = {
              fg = "#315B86",
            }

            -- Indent guides
            hl.IblIndent = {
              fg = "#12365E",
            }

            hl.IblWhitespace = {
              fg = "#12365E",
            }

            -- Current indentation / scope
            hl.IblScope = {
              fg = "#9FC3E8",
              bold = true,
            }

            -- Selection
            hl.Visual = {
              bg = "#12365E",
              fg = "#F2F4F6",
            }

            hl.Search = {
              fg = "#030507",
              bg = "#A9C8E4",
              bold = true,
            }

            hl.IncSearch = {
              fg = "#030507",
              bg = "#9FC3E8",
              bold = true,
            }

            -- Completion
            hl.Pmenu = {
              fg = "#F2F4F6",
              bg = "#090D12",
            }

            hl.PmenuSel = {
              fg = "#F2F4F6",
              bg = "#12365E",
              bold = true,
            }

            hl.PmenuBorder = {
              fg = "#4A7FB5",
              bg = "#090D12",
            }

            -- Diagnostics
            hl.DiagnosticError = { fg = "#9FC3E8" }
            hl.DiagnosticWarn  = { fg = "#A9C8E4" }
            hl.DiagnosticInfo  = { fg = "#4A7FB5" }
            hl.DiagnosticHint  = { fg = "#9AA6B2" }

            -- Git
            hl.GitSignsAdd    = { fg = "#4A7FB5" }
            hl.GitSignsChange = { fg = "#A9C8E4" }
            hl.GitSignsDelete = { fg = "#9FC3E8" }

            -- Snacks dashboard
            hl.SnacksDashboardHeader = { fg = "#9FC3E8" }
            hl.SnacksDashboardIcon   = { fg = "#4A7FB5" }
            hl.SnacksDashboardKey    = { fg = "#9FC3E8" }
            hl.SnacksDashboardDesc   = { fg = "#A9C8E4" }
            hl.SnacksDashboardFile   = { fg = "#F2F4F6" }
            hl.SnacksDashboardFooter = { fg = "#4A7FB5" }

            -- Snacks picker
            hl.SnacksPickerBorder   = { fg = "#315B86" }
            hl.SnacksPickerTitle    = { fg = "#9FC3E8" }
            hl.SnacksPickerPrompt   = { fg = "#F2F4F6", bg = "#090D12" }
            hl.SnacksPickerInput    = { fg = "#F2F4F6", bg = "#090D12" }
            hl.SnacksPickerList     = { fg = "#F2F4F6", bg = "#030507" }
            hl.SnacksPickerPreview  = { fg = "#F2F4F6", bg = "#030507" }
            hl.SnacksPickerSelected = { fg = "#F2F4F6", bg = "#12365E" }
            hl.SnacksPickerMatch   = { fg = "#9FC3E8", bold = true }
            hl.SnacksPickerDir     = { fg = "#4A7FB5" }
            hl.SnacksPickerFile    = { fg = "#F2F4F6" }

            -- Snacks input
            hl.SnacksInputBorder = { fg = "#315B86" }
            hl.SnacksInputTitle  = { fg = "#9FC3E8" }
            hl.SnacksInputNormal = {
              fg = "#F2F4F6",
              bg = "#090D12",
            }

            -- Which-key
            hl.WhichKey = {
              fg = "#9FC3E8",
            }

            hl.WhichKeyGroup = {
              fg = "#4A7FB5",
            }

            hl.WhichKeyDesc = {
              fg = "#F2F4F6",
            }

            hl.WhichKeySeparator = {
              fg = "#315B86",
            }

            -- Statusline / tabline
            hl.StatusLine = {
              fg = "#F2F4F6",
              bg = "#090D12",
            }

            hl.StatusLineNC = {
              fg = "#9AA6B2",
              bg = "#090D12",
            }

            hl.TabLine = {
              fg = "#9AA6B2",
              bg = "#090D12",
            }

            hl.TabLineFill = {
              fg = "#9AA6B2",
              bg = "#030507",
            }

            hl.TabLineSel = {
              fg = "#F2F4F6",
              bg = "#12365E",
              bold = true,
            }

            -- Telescope
            hl.TelescopeNormal = {
              fg = "#F2F4F6",
              bg = "#090D12",
            }

            hl.TelescopeBorder = {
              fg = "#315B86",
              bg = "#090D12",
            }

            hl.TelescopePrompt = {
              fg = "#F2F4F6",
              bg = "#12365E",
            }

            hl.TelescopePromptBorder = {
              fg = "#4A7FB5",
              bg = "#12365E",
            }

            hl.TelescopeSelection = {
              fg = "#F2F4F6",
              bg = "#12365E",
              bold = true,
            }

            hl.TelescopeMatching = {
              fg = "#9FC3E8",
              bold = true,
            }

            -- Neo-tree
            hl.NeoTreeNormal = {
              fg = "#F2F4F6",
              bg = "#090D12",
            }

            hl.NeoTreeDirectoryIcon = {
              fg = "#4A7FB5",
            }

            hl.NeoTreeDirectoryName = {
              fg = "#F2F4F6",
            }

            hl.NeoTreeCursorLine = {
              bg = "#12365E",
            }

            -- Syntax
            hl.Identifier = {
              fg = "#F2F4F6",
            }

            hl.Special = {
              fg = "#9FC3E8",
            }

            hl.Function = {
              fg = "#9FC3E8",
              bold = true,
            }

            hl.Keyword = {
              fg = "#4A7FB5",
              bold = true,
            }

            hl.Statement = {
              fg = "#4A7FB5",
            }

            hl.Type = {
              fg = "#F2F4F6",
            }

            hl.String = {
              fg = "#A9C8E4",
            }

            hl.Number = {
              fg = "#A9C8E4",
            }

            hl.Constant = {
              fg = "#A9C8E4",
            }

            hl.Operator = {
              fg = "#A9C8E4",
            }

            hl.Comment = {
              fg = "#9AA6B2",
              italic = true,
            }

            -- LSP references
            hl.LspReferenceText = {
              bg = "#12365E",
            }

            hl.LspReferenceRead = {
              bg = "#12365E",
            }

            hl.LspReferenceWrite = {
              bg = "#12365E",
              fg = "#9FC3E8",
            }
          end,
        },

        config = function(_, opts)
          require("tokyonight").setup(opts)
          vim.cmd.colorscheme("tokyonight-night")
        end,
      }
    '';

    plugins.lazyvim = ''
      return {
        "LazyVim/LazyVim",
        opts = {
          colorscheme = "tokyonight-night",
        },
      }
    '';

    # DaoVim dashboard
    plugins.snacks = ''
      return {
        "folke/snacks.nvim",
        opts = {
          dashboard = {
            preset = {
              header = table.concat({
                " ██████╗  █████╗  ██████╗ ",
                " ██╔══██╗██╔══██╗██╔═══██╗",
                " ██║  ██║███████║██║   ██║",
                " ██║  ██║██╔══██║██║   ██║",
                " ██████╔╝██║  ██║╚██████╔╝",
                " ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ",
                "",
                "            魔道 · DaoVim",
              }, "\n"),
            },
          },
        },
      }
    '';

    # Discord Rich Presence
    plugins.cord = ''
      return {
        dir = "${pkgs.vimPlugins.cord-nvim}",
        opts = {
          usercmds = true,
          log_level = "error",

          editor = {
            client = "neovim",
            tooltip = "DaoVim",
          },

          display = {
            theme = "default",
            flavor = "dark",
          },

          idle = {
            enable = true,
            timeout = 300000,
            text = "Cultivating in seclusion",
          },
        },
      }
    '';
  };
}
