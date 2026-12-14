{ pkgs, ... }:
#
{
  home.packages = [ pkgs.rofi ];

  xdg.configFile."rofi/config.rasi".text = ''
    configuration {
      show-icons: true;
      modes: [drun, run, window];
      combi-modes: [drun, run];
      fixed-num-lines: false;
      display-drun: "「蛊」 Gu House";
      display-run: "「炼」 Refine";
      display-window: "「窍」 Apertures";
      matching: "fuzzy";
      drun-display-format: "{name}";
    }

    * {
      void: #030507EE;
      panel: #090D12F2;
      border: #315B86;
      seal: #12365E;
      accent: #4A7FB5;
      bright: #9FC3E8;
      ink: #F2F4F6;
      mist: #A9C8E4;
      gray: #596674;
      background-color: transparent;
      text-color: @ink;
      font: "LXGW WenKai 15";
    }

    window {
      width: 42%;
      border: 2px;
      border-color: @accent;
      border-radius: 0px;
      background-color: @void;
      padding: 8px;
    }

    mainbox {
      border: 1px;
      border-color: @border;
      padding: 8px;
      background-color: @void;
      children: [ inputbar, message, listview ];
      spacing: 8px;
    }

    inputbar {
      background-color: @panel;
      border: 2px;
      border-color: @border;
      border-radius: 0px;
      padding: 10px;
      spacing: 8px;
      children: [ prompt, entry ];
    }

    prompt {
      text-color: @bright;
      str: "「蛊」>";
    }

    entry {
      text-color: @ink;
      placeholder: "Seek a Gu...";
      placeholder-color: @gray;
    }

    message {
      padding: 8px;
      border: 1px;
      border-color: @border;
      background-color: @panel;
      text-color: @mist;
    }

    listview {
      lines: 10;
      columns: 1;
      fixed-height: false;
      scrollbar: true;
      spacing: 3px;
      background-color: @void;
    }

    element {
      padding: 9px;
      spacing: 10px;
      border: 1px;
      border-color: @seal;
      border-radius: 0px;
      background-color: @panel;
      text-color: @ink;
    }

    /* Rofi's default theme styles element states explicitly, and those
       state rules beat the generic element rule above. Name every state
       so no light default background survives. */
    element normal.normal,
    element alternate.normal,
    element normal.urgent,
    element alternate.urgent,
    element normal.active,
    element alternate.active {
      background-color: @panel;
      text-color: @ink;
      border-color: @seal;
    }

    element selected.normal {
      border-color: @bright;
      background-color: @accent;
      text-color: @void;
    }

    element selected.urgent,
    element selected.active {
      border-color: @bright;
      background-color: @seal;
      text-color: @ink;
    }

    element-icon {
      size: 26px;
      background-color: transparent;
    }

    element-text {
      background-color: transparent;
      text-color: inherit;
      vertical-align: 0.5;
    }

    scrollbar {
      width: 5px;
      handle-color: @accent;
      background-color: @seal;
      border-radius: 0px;
    }
  '';
}
