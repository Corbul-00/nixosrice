{ ... }:

let
  palette = import ./palette.nix;
in
{
  programs.kitty = {
    enable = true;

    font = {
      name = "AdwaitaMono Nerd Font";
      size = 14;
    };

    settings = {
      foreground = palette.ink;
      background = palette.void;
      background_opacity = "0.88";
      dynamic_background_opacity = true;
      dim_opacity = "0.72";

      selection_foreground = palette.void;
      selection_background = palette.accent;
      url_color = palette.mist;
      cursor = palette.bright;
      cursor_text_color = palette.void;

      color0 = palette.void;
      color8 = palette.panel;
      color1 = palette.accent;
      color9 = palette.bright;
      color2 = palette.deep;
      color10 = "#2F5D8A";
      color3 = palette.mist;
      color11 = "#D7E6F2";
      color4 = palette.border;
      color12 = "#315B86";
      color5 = palette.accent;
      color13 = palette.bright;
      color6 = "#1D4E79";
      color14 = "#6FA3CF";
      color7 = palette.ink;
      color15 = "#FFFFFF";

      tab_bar_style = "separator";
      tab_bar_align = "center";
      tab_bar_background = palette.void;
      active_tab_foreground = palette.void;
      active_tab_background = palette.accent;
      inactive_tab_foreground = palette.ink;
      inactive_tab_background = palette.seal;
      tab_separator = " │ ";

      cursor_trail = 1;
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      remember_window_size = true;
      window_padding_width = 7;
    };

    keybindings = {
      "ctrl+c" = "copy_or_interrupt";
      "ctrl+v" = "paste_from_clipboard";
    };
  };
}
