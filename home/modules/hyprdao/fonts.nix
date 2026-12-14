{ pkgs, ... }:

let
  # Brush calligraphy for display moments only: lockscreen, prompts,
  # dashboard headers. Body/UI text uses LXGW WenKai below.
  daoDisplayFonts = pkgs.google-fonts.override {
    fonts = [
      "Ma Shan Zheng"
    ];
  };
in
{
  fonts.fontconfig.enable = true;

  home.packages = [
    daoDisplayFonts
    pkgs.lxgw-wenkai
    pkgs.noto-fonts-cjk-serif
    pkgs.noto-fonts-cjk-sans
    pkgs.nerd-fonts.adwaita-mono
    pkgs.nerd-fonts.symbols-only
    pkgs.font-awesome_6
  ];
}
