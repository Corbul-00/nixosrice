{ pkgs, hyprlain, ... }:

let
  # The upstream icon set ships pink/mauve folder icons. A fixed sed list
  # misses most of those shades, so recolor by hue instead: any red/pink/
  # magenta fill becomes deep blue at a similar lightness. Blues, grays,
  # and whites are left alone...
  recolorIcons = pkgs.writeText "hyprdao-recolor-icons.py" ''
    import colorsys
    import re
    import sys
    from pathlib import Path

    def dao_color(r, g, b):
        h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
        pink_hue = h < 0.08 or h > 0.82
        if pink_hue and s > 0.15 and r > b + 12:
            nr, ng, nb = colorsys.hls_to_rgb(0.585, min(max(l * 0.82, 0.14), 0.62), min(max(s, 0.38), 0.68))
            return round(nr * 255), round(ng * 255), round(nb * 255)
        return r, g, b

    def sub_hex(match):
        raw = match.group(1)
        if len(raw) == 3:
            raw = "".join(c * 2 for c in raw)
        r, g, b = (int(raw[i:i + 2], 16) for i in (0, 2, 4))
        nr, ng, nb = dao_color(r, g, b)
        return "#%02X%02X%02X" % (nr, ng, nb)

    root = Path(sys.argv[1])
    for svg in root.rglob("*.svg"):
        text = svg.read_text(errors="ignore")
        new = re.sub(r"#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})\b", sub_hex, text)
        if new != text:
            svg.write_text(new)

    try:
        from PIL import Image
    except ImportError:
        Image = None

    if Image is not None:
        for png in root.rglob("*.png"):
            try:
                img = Image.open(png).convert("RGBA")
            except Exception:
                continue
            pixels = []
            changed = False
            for r, g, b, a in img.getdata():
                nr, ng, nb = dao_color(r, g, b)
                changed = changed or (nr, ng, nb) != (r, g, b)
                pixels.append((nr, ng, nb, a))
            if changed:
                img.putdata(pixels)
                img.save(png)
  '';

  hyprdaoGtkTheme = pkgs.stdenvNoCC.mkDerivation {
    pname = "hyprdao-gtk-theme";
    version = "1.0.0";
    dontUnpack = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/themes/Hyprdao"
      cp -R ${hyprlain}/src/gtkqtxdg/src/hyprlain/. "$out/share/themes/Hyprdao/"
      chmod -R u+w "$out/share/themes/Hyprdao"

      find "$out/share/themes/Hyprdao" -type f \
        \( -name '*.css' -o -name 'index.theme' \) -exec sed -i \
        -e 's/hyprlain/Hyprdao/gI' \
        -e 's/#ce7688/#4A7FB5/gI' \
        -e 's/#ce7688/#4A7FB5/gI' \
        -e 's/#844c57/#12365E/gI' \
        -e 's/#ffb1c3/#9FC3E8/gI' \
        -e 's/#050505/#090D12/gI' \
        -e 's/#000000/#030507/gI' \
        -e 's/#c0bfbc/#F2F4F6/gI' \
        -e 's/#f6f5f4/#F2F4F6/gI' \
        -e 's/#ffffff/#F2F4F6/gI' \
        -e 's/#3584e4/#4A7FB5/gI' \
        -e 's/#1c71d8/#1D4E79/gI' \
        -e 's/#1a5fb4/#315B86/gI' \
        -e 's/#62a0ea/#9FC3E8/gI' \
        -e 's/#99c1f1/#F2F4F6/gI' {} +

      runHook postInstall
    '';
  };

  hyprdaoIcons = pkgs.stdenvNoCC.mkDerivation {
    pname = "hyprdao-icons";
    version = "1.0.0";
    dontUnpack = true;
    nativeBuildInputs = [
      pkgs.gtk3
      pkgs.librsvg
      (pkgs.python3.withPackages (ps: [ ps.pillow ]))
    ];

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/icons/Hyprdao-icons"
      cp -R ${hyprlain}/src/gtkqtxdg/src/hyprlaicons/. "$out/share/icons/Hyprdao-icons/"
      chmod -R u+w "$out/share/icons/Hyprdao-icons"

      sed -i \
        -e 's/Hyprlaicons/Hyprdao-icons/g' \
        -e 's/hyprlaicons/Hyprdao-icons/g' \
        "$out/share/icons/Hyprdao-icons/index.theme"

      scalable="$out/share/icons/Hyprdao-icons/scalable/mimetypes"
      small="$out/share/icons/Hyprdao-icons/16x16/mimetypes"

      find "$out/share/icons/Hyprdao-icons" -type f -name '*.svg' -exec sed -i \
        -e 's/#1a5fb4/#315B86/gI' \
        -e 's/#204a87/#12365E/gI' \
        -e 's/#1c71d8/#1D4E79/gI' \
        -e 's/#3584e4/#4A7FB5/gI' \
        -e 's/#4a86cf/#4A7FB5/gI' \
        -e 's/#62a0ea/#9FC3E8/gI' \
        -e 's/#98c1f1/#F2F4F6/gI' \
        -e 's/#99c1f1/#F2F4F6/gI' \
        -e 's/#b3d3f9/#A9C8E4/gI' {} +

      # Folder icons and friends: hue-shift every remaining pink/red
      # fill in the icon set to deep blue.
      python3 ${recolorIcons} "$out/share/icons/Hyprdao-icons"

      for name in \
        application-json application-ld+json application-toml application-xml \
        application-x-yaml application-yaml text-css text-javascript text-markdown \
        text-plain text-x-csrc text-x-c++src text-x-go text-x-java text-x-lua \
        text-x-markdown text-x-nix text-x-python text-x-rust text-x-toml \
        text-x-typescript text-x-yaml text-xml; do
        ln -sf text-x-generic.svg "$scalable/$name.svg"
      done

      for name in \
        application-javascript application-x-executable-script \
        application-x-shellscript text-x-script.python; do
        ln -sf text-x-script.svg "$scalable/$name.svg"
      done

      ln -sf text-html.svg "$scalable/application-xhtml+xml.svg"

      mkdir -p "$small"
      for svg in "$scalable"/*.svg; do
        name="$(basename "$svg" .svg)"
        rsvg-convert -w 16 -h 16 "$svg" -o "$small/$name.png"
      done

      gtk-update-icon-cache -f "$out/share/icons/Hyprdao-icons"
      runHook postInstall
    '';
  };
in
{
  gtk = {
    enable = true;

    font = {
      name = "LXGW WenKai";
      size = 13;
      package = pkgs.lxgw-wenkai;
    };

    theme = {
      name = "Hyprdao";
      package = hyprdaoGtkTheme;
    };

    iconTheme = {
      name = "Hyprdao-icons";
      package = hyprdaoIcons;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };

    gtk4 = {
      # Pin the theme; 26.11 default drops gtk4.theme to null.
      theme = {
        name = "Hyprdao";
        package = hyprdaoGtkTheme;
      };
      extraConfig = {
        gtk-application-prefer-dark-theme = 1;
      };
    };

  };

  home.packages = [
    pkgs.gtk3
    pkgs.gtk4
    hyprdaoGtkTheme
    hyprdaoIcons
  ];
}
