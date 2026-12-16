{ pkgs, ... }:

let
  hyprdaoWallpapers = pkgs.writeShellApplication {
    name = "hyprdao-wallpapers";

    runtimeInputs = with pkgs; [
      coreutils
      findutils
      gnugrep
      awww
      waypaper
    ];

    text = ''
      assets_root="$HOME/.config/hyprdao/assets"
      wallpaper_dir="$assets_root/wallpapers"

      state_root="$(printenv XDG_STATE_HOME || true)"
      if [[ -z "$state_root" ]]; then
        state_root="$HOME/.local/state"
      fi

      state_dir="$state_root/waypaper"
      state_file="$state_dir/hyprdao.ini"
      mkdir -p "$state_dir" "$wallpaper_dir"

      wait_for_awww() {
        for _ in $(seq 1 30); do
          if awww query >/dev/null 2>&1; then
            return 0
          fi
          sleep 0.1
        done
        printf 'hyprdao-wallpapers: awww daemon did not become ready\n' >&2
        return 1
      }

      first_wallpaper=""
      if [[ -f "$wallpaper_dir/default.png" ]]; then
        first_wallpaper="$wallpaper_dir/default.png"
      else
        first_wallpaper="$(
          find "$wallpaper_dir" -maxdepth 1 -type f \
            \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
               -o -iname '*.webp' -o -iname '*.gif' \) \
            -print | sort | head -n 1
        )"
      fi

      if (( $# > 0 )) && [[ "$1" == "--restore" ]]; then
        wait_for_awww

        if [[ -s "$state_file" ]] && grep -q '^wallpaper[[:space:]]*=' "$state_file"; then
          exec waypaper \
            --backend awww \
            --folder "$wallpaper_dir" \
            --state-file "$state_file" \
            --restore
        fi

        if [[ -n "$first_wallpaper" ]]; then
          exec awww img "$first_wallpaper" \
            --transition-type fade \
            --transition-duration 1.2
        fi

        exec awww clear 030507
      fi

      exec waypaper \
        --backend awww \
        --folder "$wallpaper_dir" \
        --state-file "$state_file" \
        "$@"
    '';
  };
in
{
  home.packages = [ hyprdaoWallpapers ];
}
