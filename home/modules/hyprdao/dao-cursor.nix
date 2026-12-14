{ lib, pkgs, ... }:

let
  reimuCursor = pkgs.stdenvNoCC.mkDerivation {
    pname = "hakurei-reimu-cursors";
    version = "1.0";

    src = ./assets/Hakurei-Reimu.tar.gz;

    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p extracted
      tar \
        --extract \
        --gzip \
        --file "$src" \
        --directory extracted \
        --no-same-owner

      # Accept both archive layouts: cursors/ at the top level, or a
      # single theme folder wrapping cursors/.
      if [ -d extracted/cursors ]; then
        themeRoot="extracted"
      else
        cursorsDir="$(find extracted -maxdepth 3 -type d -name cursors | head -n 1)"
        if [ -z "$cursorsDir" ]; then
          echo "Hakurei-Reimu.tar.gz does not contain a cursors/ directory" >&2
          exit 1
        fi
        themeRoot="$(dirname "$cursorsDir")"
      fi

      install -d "$out/share/icons/Hakurei-Reimu"
      cp -R "$themeRoot"/. "$out/share/icons/Hakurei-Reimu/"

      runHook postInstall
    '';

    meta = {
      description = "Hakurei Reimu cursor theme for Linux";
      license = lib.licenses.unfreeRedistributable;
      platforms = lib.platforms.linux;
    };
  };
in
{
  # Hyprdao owns this cursor definition; other profiles keep theirs.
  home.pointerCursor = {
    enable = true;
    name = "Hakurei-Reimu";
    package = reimuCursor;
    size = 28;
    gtk.enable = true;
    x11.enable = true;
  };
}
