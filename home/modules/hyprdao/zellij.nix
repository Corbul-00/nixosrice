{ ... }:

let
  palette = import ./palette.nix;
in
{
  programs.zellij = {
    enable = true;

    # NOT enableFishIntegration: that autostarts Zellij in every Kitty.
    # Completions are wired manually below; panes spawn your fish as-is,
    # so autocomplete, aliases and prompt work untouched inside.
    enableFishIntegration = false;

    settings = {
      theme = "hyprdao";
      default_layout = "compact";
      pane_frames = true;
      mouse_mode = true;
      copy_on_select = true;
      scroll_buffer_size = 10000;
      simplified_ui = false;
      # No session resurrection surprises: fresh seal each launch.
      session_serialization = false;
      # No startup tips / release notes: config is declarative, the
      # "don't show again" write to config.kdl would fail anyway.
      show_startup_tips = false;
      show_release_notes = false;

      themes.hyprdao = {
        fg = palette.ink;
        bg = palette.void;
        black = palette.void;
        red = palette.accent;
        green = palette.deep;
        yellow = palette.mist;
        blue = palette.border;
        magenta = palette.seal;
        cyan = "#1D4E79";
        white = palette.ink;
        orange = palette.bright;
      };
    };

    extraConfig = ''
      // Hyprdao binds: Alt is the leader, mirroring your Niri/Emacs hands.
      // Alt never collides with Niri (Super) or Doom (SPC / Ctrl),
      // and plain Space stays free for typing and fish completion.
      keybinds clear-defaults=true {
          normal {
              // Focus, same directions as Niri
              bind "Alt h" { MoveFocus "Left"; }
              bind "Alt j" { MoveFocus "Down"; }
              bind "Alt k" { MoveFocus "Up"; }
              bind "Alt l" { MoveFocus "Right"; }

              // Move the pane itself
              bind "Alt Shift h" { MovePane "Left"; }
              bind "Alt Shift j" { MovePane "Down"; }
              bind "Alt Shift k" { MovePane "Up"; }
              bind "Alt Shift l" { MovePane "Right"; }

              // Resize
              bind "Alt Ctrl h" { Resize "Increase Left"; }
              bind "Alt Ctrl j" { Resize "Increase Down"; }
              bind "Alt Ctrl k" { Resize "Increase Up"; }
              bind "Alt Ctrl l" { Resize "Increase Right"; }

              // Panes and tabs
              bind "Alt n" { NewPane; }
              bind "Alt Shift n" { NewPane "Down"; }
              bind "Alt t" { NewTab; }
              bind "Alt q" { CloseFocus; }
              bind "Alt f" { ToggleFloatingPanes; }
              bind "Alt Shift f" { ToggleFocusFullscreen; }
              bind "Alt e" { TogglePaneEmbedOrFloating; }
              bind "Alt r" { SwitchToMode "renamepane"; PaneNameInput 0; }
              bind "Alt Shift r" { SwitchToMode "renametab"; TabNameInput 0; }

              // Tabs by number, like Niri workspaces
              bind "Alt 1" { GoToTab 1; }
              bind "Alt 2" { GoToTab 2; }
              bind "Alt 3" { GoToTab 3; }
              bind "Alt 4" { GoToTab 4; }
              bind "Alt 5" { GoToTab 5; }
              bind "Alt 6" { GoToTab 6; }
              bind "Alt 7" { GoToTab 7; }
              bind "Alt 8" { GoToTab 8; }
              bind "Alt 9" { GoToTab 9; }
              bind "Alt Tab" { ToggleTab; }

              // Scroll / search / session
              bind "Alt s" { SwitchToMode "scroll"; }
              bind "Alt o" { SwitchToMode "session"; }
              bind "Alt p" { SwitchToMode "pane"; }

              // Lock: every key passes through to the app (Emacs-safe)
              bind "Alt g" { SwitchToMode "locked"; }

              bind "Alt Shift q" { Quit; }
          }

          locked {
              bind "Alt g" { SwitchToMode "normal"; }
          }

          scroll {
              bind "j" { ScrollDown; }
              bind "k" { ScrollUp; }
              bind "Ctrl d" { HalfPageScrollDown; }
              bind "Ctrl u" { HalfPageScrollUp; }
              bind "d" { PageScrollDown; }
              bind "u" { PageScrollUp; }
              bind "/" { SwitchToMode "entersearch"; }
              bind "Esc" { SwitchToMode "normal"; }
              bind "Alt s" { SwitchToMode "normal"; }
          }

          entersearch {
              bind "Enter" { SwitchToMode "search"; }
              bind "Esc" { SwitchToMode "scroll"; }
          }

          search {
              bind "n" { Search "down"; }
              bind "Shift n" { Search "up"; }
              bind "Esc" { SwitchToMode "scroll"; }
          }

          pane {
              bind "h" { MoveFocus "Left"; }
              bind "j" { MoveFocus "Down"; }
              bind "k" { MoveFocus "Up"; }
              bind "l" { MoveFocus "Right"; }
              bind "n" { NewPane; SwitchToMode "normal"; }
              bind "f" { ToggleFloatingPanes; SwitchToMode "normal"; }
              bind "Esc" { SwitchToMode "normal"; }
          }

          session {
              bind "d" { Detach; }
              bind "w" { LaunchOrFocusPlugin "session-manager" { floating true; }; SwitchToMode "normal"; }
              bind "Esc" { SwitchToMode "normal"; }
          }

          renamepane {
              bind "Enter" { SwitchToMode "normal"; }
              bind "Esc" { UndoRenamePane; SwitchToMode "normal"; }
          }

          renametab {
              bind "Enter" { SwitchToMode "normal"; }
              bind "Esc" { UndoRenameTab; SwitchToMode "normal"; }
          }
      }
    '';
  };

  # Short summon + completions, fish-side.
  programs.fish = {
    shellAliases.zj = "zellij";
    interactiveShellInit = ''
      zellij setup --generate-completion fish | source
    '';
  };
}
