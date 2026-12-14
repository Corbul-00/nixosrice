{ pkgs, ... }:

{
  # `greatlovefetch` in any terminal: a random Fang Yuan quote,
  # Chinese over English, in a Demonic Seal box sized to the terminal.
  # Rust, no external crates, built from source in ./greatlovefetch
  # (same module shape as rg-cli, but compiled by Nix instead of
  # shipping a prebuilt binary).
  # Try: greatlovefetch --list, greatlovefetch 10, greatlovefetch --help
  home.packages = [
    (pkgs.rustPlatform.buildRustPackage {
      pname = "greatlovefetch";
      version = "0.1.0";

      src = ./greatlovefetch;

      cargoLock = {
        lockFile = ./greatlovefetch/Cargo.lock;
      };

      meta = {
        description = "A random Fang Yuan quote, Chinese over English";
        mainProgram = "greatlovefetch";
      };
    })
  ];
}
