{ pkgs, ... }:

let
  greatlovefetch = pkgs.writers.writePython3Bin "greatlovefetch" { } (
    builtins.readFile ./assets/greatlovefetch.py
  );
in
{
  # `greatlovefetch` in any terminal: a random Fang Yuan quote,
  # Chinese over English, in a Demonic Seal box sized to the terminal.
  # Try: greatlovefetch --list, greatlovefetch 10, greatlovefetch --help
  home.packages = [ greatlovefetch ];
}
