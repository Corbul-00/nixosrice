{ pkgs, lib, ... }:

{
  # Cybercenter: terminal control wall, built from source like
  # greatlovefetch. Upstream themes are fixed (no custom palette yet),
  # so hyprdao fit = arctic_radar (ice-blue naval) for now; a true
  # palette patch can ride in postPatch later if we want it exact.
  home.packages = [
    (pkgs.rustPlatform.buildRustPackage {
      pname = "cybercenter";
      version = "1.12.0";

      src = pkgs.fetchFromGitHub {
        owner = "masterhej";
        repo = "cybercenter";
        rev = "88ef068bdd1129231944ebeafa84844c0e236217";
        hash = lib.fakeHash; # first build prints the real hash, paste it here
      };

      cargoHash = lib.fakeHash; # same: first build prints it

      nativeBuildInputs = [ pkgs.pkg-config ];
      buildInputs = [
        pkgs.pipewire
        pkgs.libpulseaudio
        pkgs.alsa-lib
      ];

      # Release profile upstream uses fat LTO; keep build time sane.
      CARGO_PROFILE_RELEASE_LTO = "thin";

      meta = {
        description = "Terminal control wall with live feeds and telemetry";
        mainProgram = "cybercenter";
      };
    })
  ];

  # Declarative config: arctic_radar is the closest upstream theme to
  # hyprdao (ice-blue on near-black). Press C in-app to compare others.
  xdg.configFile."cybercenter/config.toml".text = ''
    version = 2
    dashboards = []
    fps = 30
    ascii = false
    animation = true
    reduced_color = false
    theme = "arctic_radar"
    crt_scanlines = false
    fx_transitions = true
    audio_reactive = true
    ticker = true
    disabled_channels = []

    [rotation]
    enabled = true
    seconds = 12
  '';
}
