{
  config,
  pkgs,
  lib,
  ...
}:
{
  programs.yazi = {
    enable = true;
    # Pin the legacy wrapper name; 26.11 changes the default to "y".
    shellWrapperName = "yy";
    # No theme set here — the active profile sets its own palette.
  };
}
