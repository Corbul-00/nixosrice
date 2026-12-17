{ pkgs, ... }:

let
  palette = import ./palette.nix;

  # Spawn a window in a direction relative to the focused one.
  # Niri always opens new windows as a column to the right, so
  # below/above spawn first, then pull the new window into the
  # original column and walk it to the exact row requested.
  # Usage: hyprdao-spawn-directional <below|above|left|right> [cmd...]
  # With no command it spawns Kitty.
  spawnDirectional = pkgs.writeShellApplication {
    name = "hyprdao-spawn-directional";
    runtimeInputs = with pkgs; [
      niri
      jq
      coreutils
      kitty
    ];
    text = ''
      direction="$1"
      shift
      if [ "$#" -eq 0 ]; then
        set -- kitty
      fi

      focused_json="$(niri msg --json focused-window || true)"
      orig_row="$(printf '%s' "$focused_json" \
        | jq -r '.layout.pos_in_scrolling_layout[1] // empty')"
      before_ids="$(niri msg --json windows | jq -c '[.[].id]')"

      "$@" >/dev/null 2>&1 &

      new_id=""
      for _ in $(seq 1 50); do
        sleep 0.05
        new_id="$(niri msg --json windows | jq -r \
          --argjson before "$before_ids" \
          '[.[] | select(.id as $id | $before | index($id) | not)]
           | first | .id // empty')"
        if [ -n "$new_id" ]; then
          break
        fi
      done

      # Single-instance app or slow start: nothing to place.
      if [ -z "$new_id" ]; then
        exit 0
      fi

      case "$direction" in
        right)
          # Niri already opened it to the right.
          ;;
        left)
          niri msg action focus-window --id "$new_id"
          niri msg action move-column-left
          ;;
        below|above)
          # Floating or no focused window: leave it as spawned.
          if [ -z "$orig_row" ]; then
            exit 0
          fi
          niri msg action focus-window --id "$new_id"
          niri msg action consume-or-expel-window-left
          if [ "$direction" = "below" ]; then
            target=$((orig_row + 1))
          else
            target=$orig_row
          fi
          for _ in $(seq 1 30); do
            row="$(niri msg --json windows | jq -r \
              --argjson id "$new_id" \
              '.[] | select(.id == $id)
               | .layout.pos_in_scrolling_layout[1] // empty')"
            if [ -z "$row" ] || [ "$row" -le "$target" ]; then
              break
            fi
            niri msg action move-window-up
          done
          ;;
      esac
    '';
  };

  # Context-aware Super+J/K: in the overview they navigate
  # workspaces, everywhere else they focus windows in the column.
  # Niri binds have no overview-only scope, so ask the IPC.
  # Usage: hyprdao-focus-vertical <down|up>
  focusVertical = pkgs.writeShellApplication {
    name = "hyprdao-focus-vertical";
    runtimeInputs = with pkgs; [
      niri
      jq
    ];
    text = ''
      direction="$1"
      is_open="$(niri msg --json overview-state | jq -r '.is_open // false')"
      if [ "$is_open" = "true" ]; then
        niri msg action "focus-workspace-$direction"
      else
        niri msg action "focus-window-$direction"
      fi
    '';
  };
in
{
  # ╔══════════════════════════════════════════════════════════════╗
  # ║                     HYPRDAO × NIRI                         ║
  # ║        Demonic Seal, scrollable-tiling edition             ║
  # ╚══════════════════════════════════════════════════════════════╝
  #
  # Independent from hyprland.nix: Hyprland stays installed and
  # selectable at login while Niri is tested. No niri-flake input,
  # so a NixOS release upgrade has one less thing to break.
  #
  # Visual parity notes vs hyprland.nix:
  #   gaps_in 4 / gaps_out 8   -> gaps 8 (same edge, same spacing)
  #   border 2, gradient       -> border 2, same gradient, 45deg
  #   active_opacity 0.96      -> focused opacity 0.96
  #   inactive_opacity 0.78    -> unfocused opacity 0.78
  #   rounding 0               -> geometry-corner-radius 0
  #   shadow seal-blue         -> same colors below
  # Not available in Niri 25.11: background blur and dim_inactive.
  # Blur landed upstream in 26.04; a ready-to-enable rule is
  # commented at the bottom of the window-rules section.

  # Portal backends must live in the Home Manager profile:
  # NIX_XDG_DESKTOP_PORTAL_DIR points at the per-user profile,
  # so system-level extraPortals alone are invisible to the
  # frontend. Without gnome.portal here, ScreenCast vanishes
  # in Niri (Hyprland worked because hyprland.portal was here).
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
    ];
    config = {
      common.default = [ "gtk" ];
      hyprland.default = [
        "hyprland"
        "gtk"
      ];
      niri = {
        default = [
          "gtk"
          "gnome"
        ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };
  };

  xdg.configFile."niri/config.kdl".text = ''

    // ──────────────────────────────────────────────────────────────
    // ENVIRONMENT
    // ──────────────────────────────────────────────────────────────

    environment {
      XCURSOR_THEME "Hakurei-Reimu"
      XCURSOR_SIZE "28"
      HYPRCURSOR_SIZE "28"
      XFT_DPI "150"

      QT_QPA_PLATFORM "wayland"
      MOZ_ENABLE_WAYLAND "1"
      NIXOS_OZONE_WL "1"
      ELECTRON_OZONE_PLATFORM_HINT "auto"
    }


    // ──────────────────────────────────────────────────────────────
    // CURSOR (matches dao-cursor.nix: Hakurei-Reimu, size 28)
    // ──────────────────────────────────────────────────────────────

    cursor {
      xcursor-theme "Hakurei-Reimu"
      xcursor-size 28
    }


    // ──────────────────────────────────────────────────────────────
    // OUTPUT
    // ──────────────────────────────────────────────────────────────
    // Hyprland pins scale 1; pin it here too so scale can
    // never surprise us again. Mode stays preferred.
    output "eDP-1" {
      scale 1.0
    }


    // ──────────────────────────────────────────────────────────────
    // INPUT
    // ──────────────────────────────────────────────────────────────

    input {

      keyboard {
        xkb {
          layout "br"
        }
        numlock
      }

      mouse {
        accel-speed 0
      }

      touchpad {
        tap
        dwt
        drag true
        accel-speed 0.0
        accel-profile "adaptive"
        scroll-method "two-finger"
        click-method "clickfinger"
        // No natural-scroll line: off, same as Hyprland.
      }

      // Focus follows the mouse, but the strip may only scroll a
      // little because of it, so windows never jump away.
      focus-follows-mouse max-scroll-amount="10%"
    }


    // ──────────────────────────────────────────────────────────────
    // LAYOUT
    // ──────────────────────────────────────────────────────────────

    layout {

      // Hyprland gaps_in 4 + gaps_out 8 == Niri gaps 8.
      gaps 8

      center-focused-column "on-overflow"
      always-center-single-column

      // Persistent border instead of the focus ring, like Hyprland.
      focus-ring {
        off
      }

      border {
        on
        width 2
        active-gradient from="${palette.border}" to="${palette.bright}" angle=45 relative-to="window"
        inactive-color "${palette.gray}88"
        urgent-color "${palette.bright}"
      }

      shadow {
        on
        softness 18
        spread 4
        offset x=0 y=5
        draw-behind-window true
        color "${palette.seal}cc"
        inactive-color "#00000099"
      }

      tab-indicator {
        hide-when-single-tab
        place-within-column
        gap 4
        width 4
        length total-proportion=0.5
        position "right"
        gaps-between-tabs 2
        corner-radius 0
        active-color "${palette.bright}"
        inactive-color "${palette.border}"
        urgent-color "${palette.mist}"
      }

      insert-hint {
        color "${palette.accent}80"
      }

      // New windows open at 80% of the output width.
      default-column-width {
        proportion 0.80
      }

      preset-column-widths {
        proportion 0.33333
        proportion 0.5
        proportion 0.66667
        proportion 0.80
        proportion 0.95
      }

      preset-window-heights {
        proportion 0.33333
        proportion 0.5
        proportion 0.66667
        proportion 1.0
      }

      background-color "${palette.void}"
    }


    // ──────────────────────────────────────────────────────────────
    // STARTUP
    // ──────────────────────────────────────────────────────────────
    // Waybar and Dunst are systemd user services; do not spawn
    // them here or they will run twice.

    spawn-at-startup "awww-daemon"
    spawn-at-startup "hyprdao-wallpapers" "--restore"
    spawn-at-startup "nm-applet"
    spawn-at-startup "swaybg" "-i" "/home/corbul/.config/hyprdao/assets/nirioverview.png" "-m" "fill"
    // SDDM's Niri session does not export the desktop identity
    // into the systemd/D-Bus activation environment (UWSM does
    // it for Hyprland). Without this the portal frontend cannot
    // tell it is on Niri and never loads niri-portals.conf.
    spawn-at-startup "sh" "-c" "export XDG_CURRENT_DESKTOP=niri XDG_SESSION_DESKTOP=niri XDG_SESSION_TYPE=wayland; dbus-update-activation-environment --systemd XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP XDG_SESSION_TYPE WAYLAND_DISPLAY DISPLAY; systemctl --user restart xdg-desktop-portal"
    spawn-at-startup "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"


    // ──────────────────────────────────────────────────────────────
    // SCREENSHOTS
    // ──────────────────────────────────────────────────────────────

    screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"


    // ──────────────────────────────────────────────────────────────
    // ANIMATIONS (Hyprland daoEase, translated to springs)
    // ──────────────────────────────────────────────────────────────

    animations {

      workspace-switch {
        spring damping-ratio=1.0 stiffness=900 epsilon=0.0001
      }

      horizontal-view-movement {
        duration-ms 140
        curve "ease-out-expo"
      }

      window-open {
        duration-ms 180
        curve "ease-out-expo"
      }

      window-close {
        duration-ms 140
        curve "ease-out-quad"
      }

      window-movement {
        spring damping-ratio=1.0 stiffness=800 epsilon=0.0001
      }

      window-resize {
        spring damping-ratio=1.0 stiffness=800 epsilon=0.0001
      }

      recent-windows-close {
        spring damping-ratio=0.8 stiffness=850 epsilon=0.001
      }

      overview-open-close {
        spring damping-ratio=0.85 stiffness=750 epsilon=0.0001
      }

      screenshot-ui-open {
        duration-ms 180
        curve "ease-out-quad"
      }
    }


    // ──────────────────────────────────────────────────────────────
    // WINDOW RULES
    // ──────────────────────────────────────────────────────────────

    // Square Hyprdao corners everywhere.
    window-rule {
      geometry-corner-radius 0
      clip-to-geometry true
    }

    // Transparency exactly like Hyprland: 0.96 / 0.78.
    // If unfocused windows feel too bright without dim_inactive,
    // lower the second value toward 0.72.
    window-rule {
      match is-focused=true
      opacity 0.96
    }

    window-rule {
      match is-focused=false
      opacity 0.78
    }

    // Dialogs and small tools float instead of taking a column.
    window-rule {
      match app-id="^pavucontrol$"
      match app-id="^org\\.pulseaudio\\.pavucontrol$"
      match app-id="^nm-connection-editor$"
      match app-id="^blueman-manager$"
      match app-id="^org\\.gnome\\.Calculator$"
      open-floating true
    }

    // Picture-in-picture floats.
    window-rule {
      match title="^Picture-in-Picture$"
      open-floating true
    }

    // Steam's main window tiles; its popups float.
    window-rule {
      match app-id="^steam$"
      exclude title="^Steam$"
      open-floating true
    }

    // Games open fullscreen.
    window-rule {
      match app-id="^steam_app_"
      open-fullscreen true
    }

    // Keep KeePassXC out of screencasts.
    window-rule {
      match app-id="^org\\.keepassxc\\.KeePassXC$"
      block-out-from "screencast"
    }

    // BLUR, after upgrading past Niri 26.04, uncomment:
    // window-rule {
    //   background-effect {
    //     blur true
    //   }
    // }


    // ──────────────────────────────────────────────────────────────
    // LAYER-SHELL
    // ──────────────────────────────────────────────────────────────

    layer-rule {
      match namespace="^waybar$"
      opacity 1.0
    }

    layer-rule {
      match namespace="^rofi$"
      opacity 0.96
    }

    layer-rule {
    match namespace="^wallpaper$"
    place-within-backdrop true 
    }

    // ──────────────────────────────────────────────────────────────
    // WORKSPACES (Waybar shows 一 二 三 ... 十, magic hidden)
    // ──────────────────────────────────────────────────────────────

    workspace "1"
    workspace "2"
    workspace "3"
    workspace "4"
    workspace "5"
    workspace "6"
    workspace "7"
    workspace "8"
    workspace "9"
    workspace "10"
    workspace "magic"


    // ──────────────────────────────────────────────────────────────
    // OVERVIEW / RECENT WINDOWS / HOTKEY OVERLAY
    // ──────────────────────────────────────────────────────────────

    overview {
      zoom 0.55
      backdrop-color "${palette.void}"

      workspace-shadow {
        softness 28
        spread 6
        offset x=0 y=8
        color "${palette.seal}aa"
      }
    }

    recent-windows {
      debounce-ms 750
      open-delay-ms 150

      highlight {
        active-color "${palette.accent}"
        urgent-color "${palette.bright}"
        padding 30
        corner-radius 0
      }

      previews {
        max-height 480
        max-scale 0.5
      }

      binds {
        Alt+Tab { next-window; }
        Alt+Shift+Tab { previous-window; }
      }
    }

    hotkey-overlay {
      skip-at-startup
    }

    prefer-no-csd


    // ──────────────────────────────────────────────────────────────
    // KEYBINDS
    // ──────────────────────────────────────────────────────────────
    // Every Hyprland bind keeps its key. Niri-native binds are
    // added around them, never instead of them.

    binds {

      // ── Applications (same as Hyprland) ──────────────────────

      Super+Q hotkey-overlay-title="Terminal: Kitty" {
        spawn "kitty";
      }

      Super+C hotkey-overlay-title="Close Window" {
        close-window;
      }

      Super+E hotkey-overlay-title="File Manager: Thunar" {
        spawn "thunar";
      }

      Super+R hotkey-overlay-title="Application Launcher: Rofi" {
        spawn "rofi" "-show" "drun";
      }

      Super+Shift+P hotkey-overlay-title="Hyprdao Power Menu" {
        spawn "hyprdao-power";
      }

      Super+Alt+L hotkey-overlay-title="Lock: Seal Aperture" {
        spawn "hyprlock";
      }

      // ── Exit (same as Hyprland, plus Shift+E) ───────────────

      Super+M hotkey-overlay-title="Exit Niri" {
        quit;
      }

      Super+Shift+E hotkey-overlay-title="Exit Niri" {
        quit;
      }

      // ── Maximize / fullscreen / floating ─────────────────────

      Super+Shift+Q hotkey-overlay-title="Maximize Window" {
        maximize-column;
      }

      Super+Shift+F hotkey-overlay-title="Fullscreen Window" {
        fullscreen-window;
      }

      Super+F hotkey-overlay-title="Toggle Floating" {
        toggle-window-floating;
      }

      Super+Space hotkey-overlay-title="Switch Floating / Tiling Focus" {
        switch-focus-between-floating-and-tiling;
      }

      // ── Resize: Super+Shift+Plus / Minus (aliases included) ──

      Super+Shift+Equal hotkey-overlay-title="Widen Column" {
        set-column-width "+10%";
      }

      Super+Shift+Plus {
        set-column-width "+10%";
      }

      Super+Equal {
        set-column-width "+10%";
      }

      Super+Shift+Minus hotkey-overlay-title="Narrow Column" {
        set-column-width "-10%";
      }

      Super+Shift+Underscore {
        set-column-width "-10%";
      }

      Super+Minus {
        set-column-width "-10%";
      }

      Super+Alt+Equal hotkey-overlay-title="Taller Window" {
        set-window-height "+10%";
      }

      Super+Alt+Minus hotkey-overlay-title="Shorter Window" {
        set-window-height "-10%";
      }

      // Preset widths: 1/3, 1/2, 2/3, 80%, 95%.
      Super+Ctrl+R hotkey-overlay-title="Cycle Column Width" {
        switch-preset-column-width;
      }

      Super+Ctrl+Shift+R hotkey-overlay-title="Cycle Column Width Back" {
        switch-preset-column-width-back;
      }

      Super+Alt+R hotkey-overlay-title="Cycle Window Height" {
        switch-preset-window-height;
      }

      Super+Ctrl+Alt+R hotkey-overlay-title="Reset Window Height" {
        reset-window-height;
      }

      Super+G hotkey-overlay-title="Center Column" {
        center-column;
      }

      Super+Ctrl+G hotkey-overlay-title="Center Visible Columns" {
        center-visible-columns;
      }

      // ── Column stacking (P/D keep their Hyprland keys) ───────

      Super+P hotkey-overlay-title="Consume / Expel Window Left" {
        consume-or-expel-window-left;
      }

      Super+Ctrl+P hotkey-overlay-title="Consume / Expel Window Right" {
        consume-or-expel-window-right;
      }

      Super+BracketLeft {
        consume-or-expel-window-left;
      }

      Super+BracketRight {
        consume-or-expel-window-right;
      }

      Super+Comma hotkey-overlay-title="Consume Window Into Column" {
        consume-window-into-column;
      }

      Super+Period hotkey-overlay-title="Expel Window From Column" {
        expel-window-from-column;
      }

      Super+D hotkey-overlay-title="Toggle Tabbed Column" {
        toggle-column-tabbed-display;
      }

      // ── Focus (same as Hyprland) ─────────────────────────────

      Super+Left { focus-column-left; }
      Super+Right { focus-column-right; }
      Super+Up { focus-window-up; }
      Super+Down { focus-window-down; }
      Super+H { focus-column-left; }
      Super+L { focus-column-right; }
      // Vim vertical focus: windows normally, workspaces in overview.
      Super+J hotkey-overlay-title="Focus Down / Workspace Down in Overview" {
        spawn "hyprdao-focus-vertical" "down";
      }
      Super+K hotkey-overlay-title="Focus Up / Workspace Up in Overview" {
        spawn "hyprdao-focus-vertical" "up";
      }

      Super+Home { focus-column-first; }
      Super+End { focus-column-last; }

      // ── Spawn window in a direction (Kitty) ──────────────────
      // Shift+J/K spawn below/above the current window, inside
      // its column. Ctrl+Shift+H/L spawn a column left/right.

      Super+Shift+J hotkey-overlay-title="Spawn Kitty Below" {
        spawn "hyprdao-spawn-directional" "below";
      }

      Super+Shift+K hotkey-overlay-title="Spawn Kitty Above" {
        spawn "hyprdao-spawn-directional" "above";
      }

      Super+Ctrl+Shift+H hotkey-overlay-title="Spawn Kitty Left" {
        spawn "hyprdao-spawn-directional" "left";
      }

      Super+Ctrl+Shift+L hotkey-overlay-title="Spawn Kitty Right" {
        spawn "hyprdao-spawn-directional" "right";
      }

      // ── Move window: Super+Shift+H/L, Super+Ctrl+H/J/K/L ─────
      // H/L move the whole column sideways; Ctrl+J/K move the
      // window up/down inside its stacked column.

      Super+Shift+H hotkey-overlay-title="Move Column Left" {
        move-column-left;
      }

      Super+Shift+L hotkey-overlay-title="Move Column Right" {
        move-column-right;
      }

      Super+Ctrl+H { move-column-left; }
      Super+Ctrl+L { move-column-right; }

      Super+Ctrl+J hotkey-overlay-title="Move Window Down" {
        move-window-down;
      }

      Super+Ctrl+K hotkey-overlay-title="Move Window Up" {
        move-window-up;
      }

      Super+Shift+Left { move-column-left; }
      Super+Shift+Right { move-column-right; }
      Super+Shift+Down { move-window-down; }
      Super+Shift+Up { move-window-up; }

      Super+Ctrl+Home { move-column-to-first; }
      Super+Ctrl+End { move-column-to-last; }

      // ── Workspaces (same numbers as Hyprland) ────────────────

      Super+1 { focus-workspace "1"; }
      Super+2 { focus-workspace "2"; }
      Super+3 { focus-workspace "3"; }
      Super+4 { focus-workspace "4"; }
      Super+5 { focus-workspace "5"; }
      Super+6 { focus-workspace "6"; }
      Super+7 { focus-workspace "7"; }
      Super+8 { focus-workspace "8"; }
      Super+9 { focus-workspace "9"; }
      Super+0 { focus-workspace "10"; }

      Super+Shift+1 { move-column-to-workspace "1"; }
      Super+Shift+2 { move-column-to-workspace "2"; }
      Super+Shift+3 { move-column-to-workspace "3"; }
      Super+Shift+4 { move-column-to-workspace "4"; }
      Super+Shift+5 { move-column-to-workspace "5"; }
      Super+Shift+6 { move-column-to-workspace "6"; }
      Super+Shift+7 { move-column-to-workspace "7"; }
      Super+Shift+8 { move-column-to-workspace "8"; }
      Super+Shift+9 { move-column-to-workspace "9"; }
      Super+Shift+0 { move-column-to-workspace "10"; }

      // Move only the window, not its whole column.
      Super+Ctrl+1 { move-window-to-workspace "1"; }
      Super+Ctrl+2 { move-window-to-workspace "2"; }
      Super+Ctrl+3 { move-window-to-workspace "3"; }
      Super+Ctrl+4 { move-window-to-workspace "4"; }
      Super+Ctrl+5 { move-window-to-workspace "5"; }
      Super+Ctrl+6 { move-window-to-workspace "6"; }
      Super+Ctrl+7 { move-window-to-workspace "7"; }
      Super+Ctrl+8 { move-window-to-workspace "8"; }
      Super+Ctrl+9 { move-window-to-workspace "9"; }
      Super+Ctrl+0 { move-window-to-workspace "10"; }

      // ── Magic workspace (Hyprland special:magic) ─────────────

      Super+S hotkey-overlay-title="Focus Magic Workspace" {
        focus-workspace "magic";
      }

      Super+Shift+S hotkey-overlay-title="Move Column to Magic" {
        move-column-to-workspace "magic";
      }

      // ── Workspace travel ─────────────────────────────────────

      Super+U hotkey-overlay-title="Workspace Down" {
        focus-workspace-down;
      }

      Super+I hotkey-overlay-title="Workspace Up" {
        focus-workspace-up;
      }

      Super+Ctrl+U { move-column-to-workspace-down; }
      Super+Ctrl+I { move-column-to-workspace-up; }
      Super+Shift+U { move-workspace-down; }
      Super+Shift+I { move-workspace-up; }

      Super+Tab { focus-workspace-previous; }

      Super+WheelScrollDown cooldown-ms=150 {
        focus-workspace-down;
      }

      Super+WheelScrollUp cooldown-ms=150 {
        focus-workspace-up;
      }

      Super+WheelScrollRight cooldown-ms=100 {
        focus-column-right;
      }

      Super+WheelScrollLeft cooldown-ms=100 {
        focus-column-left;
      }

      // ── Overview and help ────────────────────────────────────

      Super+O repeat=false hotkey-overlay-title="Niri Overview" {
        toggle-overview;
      }

      Super+Shift+Slash hotkey-overlay-title="Show Hotkeys" {
        show-hotkey-overlay;
      }

      Super+Escape allow-inhibiting=false {
        toggle-keyboard-shortcuts-inhibit;
      }

      // ── Volume / brightness / media (same as Hyprland) ───────

      XF86AudioRaiseVolume allow-when-locked=true {
        spawn "wpctl" "set-volume" "-l" "1" "@DEFAULT_AUDIO_SINK@" "5%+";
      }

      XF86AudioLowerVolume allow-when-locked=true {
        spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-";
      }

      XF86AudioMute allow-when-locked=true {
        spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle";
      }

      XF86AudioMicMute allow-when-locked=true {
        spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle";
      }

      XF86MonBrightnessUp allow-when-locked=true {
        spawn "brightnessctl" "-e4" "-n2" "set" "5%+";
      }

      XF86MonBrightnessDown allow-when-locked=true {
        spawn "brightnessctl" "-e4" "-n2" "set" "5%-";
      }

      XF86AudioNext allow-when-locked=true {
        spawn "playerctl" "next";
      }

      XF86AudioPrev allow-when-locked=true {
        spawn "playerctl" "previous";
      }

      XF86AudioPlay allow-when-locked=true {
        spawn "playerctl" "play-pause";
      }

      XF86AudioPause allow-when-locked=true {
        spawn "playerctl" "play-pause";
      }

      // ── Screenshots (Niri built-in UI) ───────────────────────

      Super+Print { screenshot-window; }
      Super+Shift+Print { screenshot; }
      Super+Alt+Print { screenshot; }
      Print { screenshot-screen; }
      Super+Ctrl+Print { screenshot-screen; }

      // ── Wallpaper (same as Hyprland) ─────────────────────────

      Super+W {
        spawn "waypaper";
      }

      Super+Shift+W {
        spawn "hyprdao-wallpapers";
      }
    }
  '';

  home.packages = with pkgs; [
    xwayland-satellite
    awww
    swaybg
    wl-clipboard
    polkit_gnome
    spawnDirectional
    focusVertical
  ];
}
