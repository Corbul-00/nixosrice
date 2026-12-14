{ pkgs, ... }:

let
  # Keep the vectors self-contained in this module. This guarantees that the
  # icon derivation has explicit store inputs even if a flake source snapshot
  # omits the optional assets directory.
  iconSources = {
    lock = pkgs.writeText "hyprdao-wlogout-lock.svg" ''
      <svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
        <g fill="none" stroke-linecap="round" stroke-linejoin="round">
          <g stroke="#315B86" stroke-width="13"><path d="M40 57V43a24 24 0 0 1 48 0v14"/><rect x="27" y="56" width="74" height="56" rx="6"/><path d="M64 78v13"/></g>
          <g stroke="#F2F4F6" stroke-width="7"><path d="M40 57V43a24 24 0 0 1 48 0v14"/><rect x="27" y="56" width="74" height="56" rx="6"/><path d="M64 78v13"/></g>
        </g>
      </svg>
    '';
    logout = pkgs.writeText "hyprdao-wlogout-logout.svg" ''
      <svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
        <g fill="none" stroke-linecap="round" stroke-linejoin="round">
          <g stroke="#315B86" stroke-width="13"><path d="M70 23H31v82h39"/><path d="M54 64h53M89 46l18 18-18 18"/></g>
          <g stroke="#F2F4F6" stroke-width="7"><path d="M70 23H31v82h39"/><path d="M54 64h53M89 46l18 18-18 18"/></g>
        </g>
      </svg>
    '';
    suspend = pkgs.writeText "hyprdao-wlogout-suspend.svg" ''
      <svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
        <path d="M91 91A43 43 0 0 1 51 22a45 45 0 1 0 40 69Z" fill="#F2F4F6" stroke="#315B86" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>
      </svg>
    '';
    hibernate = pkgs.writeText "hyprdao-wlogout-hibernate.svg" ''
      <svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
        <g fill="none" stroke-linecap="round" stroke-linejoin="round">
          <g stroke="#315B86" stroke-width="13"><path d="M64 20v88M26 42l76 44M26 86l76-44"/><path d="m64 20-10 11M64 20l10 11M64 108l-10-11M64 108l10-11"/><path d="m26 42 15 2M26 42l6 14M102 86l-15-2M102 86l-6-14"/><path d="m26 86 6-14M26 86l15-2M102 42l-6 14M102 42l-15 2"/></g>
          <g stroke="#F2F4F6" stroke-width="7"><path d="M64 20v88M26 42l76 44M26 86l76-44"/><path d="m64 20-10 11M64 20l10 11M64 108l-10-11M64 108l10-11"/><path d="m26 42 15 2M26 42l6 14M102 86l-15-2M102 86l-6-14"/><path d="m26 86 6-14M26 86l15-2M102 42l-6 14M102 42l-15 2"/></g>
        </g>
      </svg>
    '';
    reboot = pkgs.writeText "hyprdao-wlogout-reboot.svg" ''
      <svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
        <g fill="none" stroke-linecap="round" stroke-linejoin="round">
          <g stroke="#315B86" stroke-width="13"><path d="M99 51A41 41 0 1 0 101 82"/><path d="M99 51V27H75"/></g>
          <g stroke="#F2F4F6" stroke-width="7"><path d="M99 51A41 41 0 1 0 101 82"/><path d="M99 51V27H75"/></g>
        </g>
      </svg>
    '';
    shutdown = pkgs.writeText "hyprdao-wlogout-shutdown.svg" ''
      <svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
        <g fill="none" stroke-linecap="round" stroke-linejoin="round">
          <g stroke="#315B86" stroke-width="13"><path d="M64 18v47"/><path d="M42 34a43 43 0 1 0 44 0"/></g>
          <g stroke="#F2F4F6" stroke-width="7"><path d="M64 18v47"/><path d="M42 34a43 43 0 1 0 44 0"/></g>
        </g>
      </svg>
    '';
  };

  # Render deterministic PNGs because GTK/Wlogout may not discover the SVG
  # pixbuf loader when launched from Hyprland on NixOS.
  wlogoutIcons =
    pkgs.runCommand "hyprdao-wlogout-icons"
      {
        nativeBuildInputs = [ pkgs.librsvg ];
      }
      ''
        mkdir -p "$out"
        rsvg-convert --width 128 --height 128 "${iconSources.lock}" --output "$out/lock.png"
        rsvg-convert --width 128 --height 128 "${iconSources.logout}" --output "$out/logout.png"
        rsvg-convert --width 128 --height 128 "${iconSources.suspend}" --output "$out/suspend.png"
        rsvg-convert --width 128 --height 128 "${iconSources.hibernate}" --output "$out/hibernate.png"
        rsvg-convert --width 128 --height 128 "${iconSources.reboot}" --output "$out/reboot.png"
        rsvg-convert --width 128 --height 128 "${iconSources.shutdown}" --output "$out/shutdown.png"
      '';

  buttons = [
    {
      label = "lock";
      action = "hyprlock";
      text = "Seal Aperture";
      keybind = "l";
    }
    {
      label = "logout";
      action = "hyprctl dispatch exit";
      text = "Leave the Clan";
      keybind = "e";
    }
    {
      label = "suspend";
      action = "sh -c 'hyprlock & sleep 1; systemctl suspend'";
      text = "Enter Seclusion";
      keybind = "u";
    }
    {
      label = "hibernate";
      action = "sh -c 'hyprlock & sleep 1; systemctl hibernate'";
      text = "Deep Seclusion";
      keybind = "h";
    }
    {
      label = "reboot";
      action = "systemctl reboot";
      text = "Spring Autumn Cicada";
      keybind = "r";
    }
    {
      label = "shutdown";
      action = "systemctl poweroff";
      text = "Return to Nature";
      keybind = "s";
    }
  ];

  hyprdaoPower = pkgs.writeShellApplication {
    name = "hyprdao-power";
    runtimeInputs = [ pkgs.wlogout ];
    text = ''
      layout="$HOME/.config/wlogout-hyprdao/layout"
      style="$HOME/.config/wlogout-hyprdao/style.css"

      if ! wlogout \
        --protocol layer-shell \
        --layout "$layout" \
        --css "$style" \
        --buttons-per-row 3 \
        --margin 120 \
        --show-binds; then
        exec wlogout \
          --protocol xdg \
          --layout "$layout" \
          --css "$style" \
          --buttons-per-row 3 \
          --margin 120 \
          --show-binds
      fi
    '';
  };
in
{
  xdg.configFile."wlogout-hyprdao/layout".text =
    pkgs.lib.concatMapStringsSep "\n" builtins.toJSON
      buttons;

  xdg.configFile."wlogout-hyprdao/style.css".text = ''
    * {
      all: unset;
      font-family: "Ma Shan Zheng", "LXGW WenKai", "AdwaitaMono Nerd Font";
      font-size: 20px;
      font-weight: bold;
    }

    window {
      background-color: rgba(13, 13, 13, 0.90);
    }

    button {
      color: #F2F4F6;
      background-color: rgba(27, 27, 27, 0.94);
      background-repeat: no-repeat;
      background-position: center 35%;
      background-size: 88px 88px;
      border: 2px solid #315B86;
      outline: 1px solid #596674;
      outline-offset: -7px;
      border-radius: 0;
      margin: 8px;
      padding-top: 110px;
    }

    #lock {
      background-image: image(url("${wlogoutIcons}/lock.png"));
    }

    #logout {
      background-image: image(url("${wlogoutIcons}/logout.png"));
    }

    #suspend {
      background-image: image(url("${wlogoutIcons}/suspend.png"));
    }

    #hibernate {
      background-image: image(url("${wlogoutIcons}/hibernate.png"));
    }

    #reboot {
      background-image: image(url("${wlogoutIcons}/reboot.png"));
    }

    #shutdown {
      background-image: image(url("${wlogoutIcons}/shutdown.png"));
    }

    button:focus,
    button:active,
    button:hover {
      color: #030507;
      background-color: #4A7FB5;
      border: 3px solid #9FC3E8;
    }

    #shutdown:focus,
    #shutdown:active,
    #shutdown:hover {
      background-color: #9FC3E8;
    }
  '';

  home.packages = [
    pkgs.wlogout
    hyprdaoPower
  ];
}
