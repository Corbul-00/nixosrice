{ pkgs, ... }:

let
  assets = toString ./assets;
  customLockscreen = "${assets}/lockscreen.png";
  lockscreenPath =
    if builtins.pathExists customLockscreen then customLockscreen else "screenshot";
in
{
  programs.hyprlock = {
    enable = true;
    package = pkgs.hyprlock;

    settings = {
      general = {
        disable_loading_bar = true;
        hide_cursor = true;
        grace = 0;
        immediate_render = true;
      };

      background = [
        {
          monitor = "";
          path = lockscreenPath;
          color = "rgb(030507)";
          blur_passes = 3;
          blur_size = 6;
          brightness = 0.42;
          contrast = 1.05;
          vibrancy = 0.15;
        }
      ];

      input-field = [
        {
          monitor = "";
          size = "360, 54";
          outline_thickness = 2;
          dots_size = 0.24;
          dots_spacing = 0.28;
          outer_color = "rgb(4A7FB5)";
          inner_color = "rgba(090D12dd)";
          font_color = "rgb(F2F4F6)";
          check_color = "rgb(A9C8E4)";
          fail_color = "rgb(9FC3E8)";
          fade_on_empty = false;
          placeholder_text = "<i>空窍 · Open your aperture...</i>";
          fail_text = "<i>Heaven's will resists. Again.</i>";
          hide_input = false;
          rounding = 0;
          position = "0, -175";
          halign = "center";
          valign = "center";
        }
      ];

      label = [
        {
          monitor = "";
          text = "cmd[update:1000] date +'%H:%M'";
          color = "rgb(9FC3E8)";
          font_size = 64;
          font_family = "Ma Shan Zheng";
          position = "0, 70";
          halign = "center";
          valign = "center";
        }
        {
          monitor = "";
          text = "cmd[update:60000] date +'%A, %d %B'";
          color = "rgb(F2F4F6)";
          font_size = 18;
          font_family = "LXGW WenKai";
          position = "0, 10";
          halign = "center";
          valign = "center";
        }
        {
          monitor = "";
          text = "魔道 · The demonic path remembers you, $USER.";
          color = "rgb(A9C8E4)";
          font_size = 17;
          font_family = "LXGW WenKai";
          position = "0, -105";
          halign = "center";
          valign = "center";
        }
        {
          monitor = "";
          text = "命";
          color = "rgb(F2F4F6)";
          font_size = 34;
          font_family = "Ma Shan Zheng";
          position = "0, 175";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };
}
