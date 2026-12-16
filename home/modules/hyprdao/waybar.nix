{ pkgs, ... }:

let
  palette = import ./palette.nix;

  # ────────────────────────────────────────────────────────────────
  # One bar, two compositors.
  #
  # Both configs are generated from this single shared base, so
  # Hyprland and Niri can never drift apart visually. Only the
  # workspace/window modules differ. A tiny launcher picks the
  # right config at session start; the systemd service below is
  # the only Waybar that ever runs.
  # ────────────────────────────────────────────────────────────────

  baseSettings = {
    layer = "top";
    position = "top";
    height = 32;
    spacing = 0;

    "modules-right" = [
      "network"
      "pulseaudio"
      "clock"
      "battery"
      "custom/power"
      "group/hiddentray"
    ];

    "custom/seal" = {
      format = "魔道";
      tooltip = false;
    };

    network = {
      family = "ipv4";
      "format-ethernet" = "󰈀";
      "format-wifi" = "{icon}";
      "format-linked" = "󱘖";
      "format-disconnected" = "󰤮";
      "format-icons" = [
        "󰤫"
        "󰤯"
        "󰤟"
        "󰤢"
        "󰤥"
        "󰤨"
      ];
      "on-click" = "kitty -e nmtui";
      "tooltip-format" = "Heaven's Will {icon} {signalStrength}% [{essid} - {ifname}]\\n{ipaddr}/{cidr}";
      "format-alt" = "{icon} {signalStrength}%";
    };

    pulseaudio = {
      format = "{icon}  {volume}%";
      "format-bluetooth" = " {icon} {volume}%";
      "format-muted" = "󰝟 silenced";
      "format-icons" = {
        default = [
          "󰕿"
          "󰖀"
          "󰕾"
        ];
        headphone = "";
        headset = "󰋎";
        "hands-free" = "󰋎";
        phone = "";
        portable = "";
      };
      "scroll-step" = 1;
      "on-click" = "pavucontrol";
      "max-volume" = 150;
    };

    clock = {
      format = "{:%H:%M}";
      "format-alt" = "{:%d/%m/%Y}";
      "tooltip-format" = "<big>Heavenly Time {:%Y %B}</big>\\n<tt><small>{calendar}</small></tt>";
    };

    battery = {
      format = "{capacity}% {icon}";
      "format-charging" = "󰂄 {capacity}%";
      "format-plugged" = "󰂄 {capacity}%";
      "format-full" = "󰁹 {capacity}%";
      "format-icons" = [
        "󰁺"
        "󰁻"
        "󰁼"
        "󰁽"
        "󰁾"
        "󰁿"
        "󰂀"
        "󰂁"
        "󰂂"
        "󰁹"
      ];
      states = {
        warning = 30;
        critical = 15;
      };
    };

    "custom/power" = {
      format = "";
      tooltip = false;
      "on-click" = "hyprdao-power";
    };

    "group/hiddentray" = {
      orientation = "horizontal";
      modules = [
        "custom/eye"
        "cpu"
        "memory"
        "tray"
      ];
      drawer = {
        "transition-duration" = 250;
        "transition-left-to-right" = false;
        "click-to-reveal" = true;
      };
    };

    "custom/eye" = {
      format = "󰈈";
      # Keep this module event-free. A child click handler intercepts the
      # group drawer event and prevents the interactive tray from opening.
      # The parent drawer now owns the click exactly like Hyprlain does.
      tooltip = false;
    };

    cpu = {
      format = "  {usage}%";
      "tooltip-format" = "Aperture CPU: {usage}%";
    };

    memory = {
      format = "  {percentage}%";
      "tooltip-format" = "Primeval Sea RAM: {used:0.1f}/{total:0.1f} GiB";
    };

    tray = {
      "icon-size" = 19;
      "show-passive-items" = true;
      spacing = 5;
    };
  };

  hyprlandSettings = baseSettings // {
    "modules-left" = [
      "custom/seal"
      "hyprland/workspaces"
    ];
    "modules-center" = [ "hyprland/window" ];

    "hyprland/workspaces" = {
      "active-only" = false;
      "all-outputs" = true;
      "disable-scroll" = true;
      "sort-by-number" = true;
      format = "{name}";
      "on-click" = "activate";
    };

    "hyprland/window" = {
      format = "{title}";
      "separate-outputs" = true;
      "max-length" = 72;
    };
  };

  niriSettings = baseSettings // {
    "modules-left" = [
      "custom/seal"
      "niri/workspaces"
    ];
    "modules-center" = [ "niri/window" ];

    # Niri workspaces are named "1".."10" and "magic" in
    # niri.nix; the kanji live here. Magic shows as 魔 and
    # Niri's trailing empty workspace shows as ○, both kept
    # visible on purpose (Rascal likes how it looks).
    "niri/workspaces" = {
      "all-outputs" = true;
      format = "{icon}";
      "format-icons" = {
        "1" = "一";
        "2" = "二";
        "3" = "三";
        "4" = "四";
        "5" = "五";
        "6" = "六";
        "7" = "七";
        "8" = "八";
        "9" = "九";
        "10" = "十";
        magic = "魔";
        default = "○";
      };
    };

    "niri/window" = {
      format = "{title}";
      "separate-outputs" = true;
      "max-length" = 72;
    };
  };

  # Picks the config matching the running compositor.
  # Environment first, process check as fallback, because the
  # systemd user environment does not always carry every
  # compositor variable.
  waybarLauncher = pkgs.writeShellApplication {
    name = "hyprdao-waybar";
    runtimeInputs = with pkgs; [
      waybar
      procps
    ];
    text = ''
      config_dir="$HOME/.config/waybar"

      if [[ -n "''${NIRI_SOCKET:-}" ]] || pgrep -x niri >/dev/null; then
        exec waybar \
          --config "$config_dir/config-niri.json" \
          --style "$config_dir/style.css"
      elif [[ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] || pgrep -x Hyprland >/dev/null; then
        exec waybar \
          --config "$config_dir/config-hyprland.json" \
          --style "$config_dir/style.css"
      else
        exec waybar \
          --config "$config_dir/config-hyprland.json" \
          --style "$config_dir/style.css"
      fi
    '';
  };
in
{
  programs.waybar = {
    enable = true;

    # The compositor-aware service below replaces the stock one.
    systemd.enable = false;

    # Stock config/style files: Hyprland variant, so running
    # `waybar` by hand still behaves like it always did.
    settings = [ hyprlandSettings ];

    style = ''
      * {
        font-family: "LXGW WenKai", "AdwaitaMono Nerd Font", "Font Awesome 6 Free", sans-serif;
        font-size: 15px;
        font-weight: 600;
        min-height: 0;
        border-radius: 0;
        text-shadow: none;
        box-shadow: none;
      }

      window#waybar {
        color: ${palette.ink};
        background: alpha(${palette.void}, 0.88);
        border-style: solid;
        border-color: ${palette.accent};
        border-width: 0 0 2px 0;
      }

      #custom-seal {
        color: #F2F4F6;
        background: ${palette.seal};
        border-right: 2px solid ${palette.border};
        padding: 0 12px;
        font-family: "Ma Shan Zheng", "LXGW WenKai", sans-serif;
        font-size: 17px;
      }

      #workspaces {
        background: alpha(${palette.panel}, 0.90);
        border-right: 2px solid ${palette.border};
      }

      #workspaces button {
        color: ${palette.ink};
        background: transparent;
        border: 0;
        border-right: 1px solid ${palette.seal};
        padding: 0 9px;
        margin: 0;
      }

      #workspaces button:hover {
        color: ${palette.void};
        background: ${palette.mist};
      }

      /* Hyprland: .visible   Niri: .active (on its output) */
      #workspaces button.visible,
      #workspaces button.active {
        color: ${palette.ink};
        background: ${palette.seal};
      }

      /* Empty named workspaces recede. Declared before the
         focused rules so an empty focused workspace still
         gets the accent treatment. */
      #workspaces button.empty {
        color: ${palette.muted};
      }

      /* Focused workspace: .active in Hyprland, .focused in
         Niri (where it also carries .active on one output).
         Declared last so it wins over .visible/.empty. */
      #workspaces button.active,
      #workspaces button.focused {
        color: ${palette.void};
        background: ${palette.accent};
        border-color: ${palette.bright};
      }

      #workspaces button.urgent {
        color: ${palette.void};
        background: ${palette.bright};
      }

      #window {
        color: ${palette.ink};
        background: alpha(${palette.panel}, 0.74);
        border-left: 2px solid ${palette.border};
        border-right: 2px solid ${palette.border};
        padding: 0 16px;
      }

      #custom-seal,
      #network,
      #pulseaudio,
      #clock,
      #battery,
      #custom-power,
      #custom-eye,
      #cpu,
      #memory,
      #tray {
        color: ${palette.ink};
        background: alpha(${palette.panel}, 0.88);
        border-left: 1px solid ${palette.border};
        padding: 0 9px;
      }

      #network:hover,
      #pulseaudio:hover,
      #clock:hover,
      #battery:hover,
      #custom-eye:hover,
      #cpu:hover,
      #memory:hover {
        color: ${palette.bright};
        background: ${palette.seal};
      }

      #clock {
        color: ${palette.mist};
      }

      #pulseaudio.muted,
      #network.disconnected,
      #battery.warning {
        color: ${palette.accent};
      }

      #battery.critical:not(.charging) {
        color: ${palette.void};
        background: ${palette.bright};
      }

      #custom-power {
        color: ${palette.bright};
        border: 2px solid ${palette.accent};
        border-width: 0 2px;
        padding: 0 11px;
      }

      #custom-power:hover {
        color: ${palette.void};
        background: ${palette.bright};
      }

      #custom-eye {
        color: ${palette.bright};
        padding: 0 11px;
      }

      tooltip,
      tooltip * {
        color: ${palette.ink};
        background: ${palette.panel};
        border-color: ${palette.accent};
        border-radius: 0;
      }

      #tray menu {
        color: ${palette.ink};
        background: ${palette.panel};
        border: 2px solid ${palette.accent};
        border-radius: 0;
      }
    '';
  };

  # The two generated configs the launcher chooses between.
  xdg.configFile."waybar/config-hyprland.json".text = builtins.toJSON [ hyprlandSettings ];

  xdg.configFile."waybar/config-niri.json".text = builtins.toJSON [ niriSettings ];

  systemd.user.services.waybar = {
    Unit = {
      Description = "Waybar (Hyprdao, compositor-aware)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      Requisite = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${waybarLauncher}/bin/hyprdao-waybar";
      Restart = "on-failure";
      RestartSec = 2;
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  home.packages = with pkgs; [
    pavucontrol
    rofi
    waybarLauncher
  ];
}
