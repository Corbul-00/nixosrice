{ ... }:

let
  void = "#030507";
  panel = "#090D12";
  border = "#315B86";
  seal = "#12365E";
  accent = "#4A7FB5";
  bright = "#9FC3E8";
  ink = "#F2F4F6";
  mist = "#A9C8E4";

  icon = name: text: fg: {
    inherit name text fg;
  };
in
{
  # Yazi itself remains enabled by modules/yazi/default.nix. Only its palette
  # changes while Hyprdao is the selected profile.
  programs.yazi.theme = {
    mgr = {
      cwd = {
        fg = bright;
      };
      hovered = {
        fg = ink;
        bg = seal;
        bold = true;
      };
      preview_hovered = {
        underline = true;
      };
      find_keyword = {
        fg = bright;
        bold = true;
        italic = true;
        underline = true;
      };
      find_position = {
        fg = mist;
        bg = "reset";
        bold = true;
      };
      symlink_target = {
        fg = mist;
        italic = true;
      };
      marker_copied = {
        fg = accent;
        bg = accent;
      };
      marker_cut = {
        fg = border;
        bg = border;
      };
      marker_marked = {
        fg = ink;
        bg = ink;
      };
      marker_selected = {
        fg = bright;
        bg = bright;
      };
      count_copied = {
        fg = void;
        bg = accent;
      };
      count_cut = {
        fg = ink;
        bg = border;
      };
      count_selected = {
        fg = void;
        bg = bright;
      };
      border_symbol = "│";
      border_style = {
        fg = border;
      };
      syntect_theme = "";
    };

    tabs = {
      active = {
        fg = void;
        bg = accent;
        bold = true;
      };
      inactive = {
        fg = ink;
        bg = seal;
      };
      sep_inner = {
        open = "";
        close = "";
      };
      sep_outer = {
        open = "";
        close = "";
      };
    };

    mode = {
      normal_main = {
        fg = void;
        bg = accent;
        bold = true;
      };
      normal_alt = {
        fg = accent;
        bg = seal;
      };
      select_main = {
        fg = void;
        bg = bright;
        bold = true;
      };
      select_alt = {
        fg = bright;
        bg = seal;
      };
      unset_main = {
        fg = ink;
        bg = border;
        bold = true;
      };
      unset_alt = {
        fg = border;
        bg = panel;
      };
    };

    status = {
      overall = {
        fg = ink;
        bg = void;
      };
      sep_left = {
        open = "";
        close = "";
      };
      sep_right = {
        open = "";
        close = "";
      };
      perm_sep = {
        fg = border;
      };
      perm_type = {
        fg = accent;
      };
      perm_read = {
        fg = ink;
      };
      perm_write = {
        fg = bright;
      };
      perm_exec = {
        fg = mist;
      };
      progress_label = {
        fg = ink;
        bold = true;
      };
      progress_normal = {
        fg = bright;
        bg = seal;
      };
      progress_error = {
        fg = void;
        bg = bright;
      };
    };

    which = {
      cols = 3;
      mask = {
        bg = void;
      };
      cand = {
        fg = bright;
      };
      rest = {
        fg = border;
      };
      desc = {
        fg = ink;
      };
      separator = "  ";
      separator_style = {
        fg = seal;
      };
    };

    confirm = {
      border = {
        fg = bright;
      };
      title = {
        fg = ink;
      };
      content = {
        fg = ink;
      };
      list = {
        fg = accent;
      };
      btn_yes = {
        fg = void;
        bg = accent;
        bold = true;
      };
      btn_no = {
        fg = ink;
        bg = seal;
      };
      btn_labels = [
        "  [Y]es  "
        "  (N)o  "
      ];
    };

    spot = {
      border = {
        fg = bright;
      };
      title = {
        fg = ink;
      };
      tbl_col = {
        fg = accent;
      };
      tbl_cell = {
        fg = ink;
        bg = seal;
      };
    };

    notify = {
      title_info = {
        fg = accent;
      };
      title_warn = {
        fg = mist;
      };
      title_error = {
        fg = bright;
      };
      icon_info = "";
      icon_warn = "";
      icon_error = "";
    };

    pick = {
      border = {
        fg = bright;
      };
      active = {
        fg = void;
        bg = accent;
        bold = true;
      };
      inactive = {
        fg = ink;
      };
    };

    input = {
      border = {
        fg = bright;
      };
      title = {
        fg = ink;
      };
      value = {
        fg = ink;
      };
      selected = {
        fg = void;
        bg = accent;
      };
    };

    cmp = {
      border = {
        fg = bright;
      };
      active = {
        fg = void;
        bg = accent;
        bold = true;
      };
      inactive = {
        fg = ink;
      };
      icon_file = "";
      icon_folder = "";
      icon_command = "";
    };

    tasks = {
      border = {
        fg = bright;
      };
      title = {
        fg = ink;
      };
      hovered = {
        fg = bright;
        underline = true;
      };
    };

    help = {
      on = {
        fg = bright;
      };
      run = {
        fg = accent;
      };
      desc = {
        fg = ink;
      };
      hovered = {
        fg = void;
        bg = accent;
        bold = true;
      };
      footer = {
        fg = void;
        bg = bright;
      };
    };

    filetype.rules = [
      {
        mime = "inode/directory";
        fg = accent;
      }
      {
        mime = "image/*";
        fg = mist;
      }
      {
        mime = "{audio,video}/*";
        fg = border;
      }
      {
        mime = "application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
        fg = border;
      }
      {
        mime = "application/{pdf,doc,rtf}";
        fg = bright;
      }
      {
        mime = "text/*";
        fg = ink;
      }
      {
        url = "*";
        is = "orphan";
        fg = mist;
        bg = panel;
      }
      {
        url = "*";
        is = "exec";
        fg = bright;
        bold = true;
      }
      {
        url = "*";
        fg = ink;
      }
      {
        url = "*/";
        fg = accent;
      }
    ];

    icon.prepend_exts = [
      (icon "nix" "" bright)
      (icon "json" "" accent)
      (icon "json5" "" accent)
      (icon "jsonc" "" accent)
      (icon "html" "" bright)
      (icon "htm" "" bright)
      (icon "css" "" accent)
      (icon "scss" "" accent)
      (icon "xml" "󰗀" border)
      (icon "toml" "" accent)
      (icon "yaml" "" accent)
      (icon "yml" "" accent)
      (icon "md" "" mist)
      (icon "txt" "󰈙" ink)
      (icon "conf" "" border)
      (icon "ini" "" border)
      (icon "sh" "" bright)
      (icon "fish" "" bright)
      (icon "py" "" accent)
      (icon "lua" "" accent)
      (icon "js" "" mist)
      (icon "ts" "" accent)
      (icon "rs" "" bright)
      (icon "go" "" accent)
      (icon "c" "" border)
      (icon "cpp" "" border)
      (icon "lock" "" border)
    ];

    icon.prepend_files = [
      (icon "flake.nix" "" bright)
      (icon "flake.lock" "" border)
      (icon "package.json" "" accent)
      (icon "package-lock.json" "" border)
      (icon ".gitignore" "" border)
      (icon ".env" "" mist)
    ];
  };
}
