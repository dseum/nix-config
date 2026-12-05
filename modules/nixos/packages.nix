{ pkgs }:
let
  shared-packages = import ../shared/packages.nix { inherit pkgs; };
in
shared-packages
++ [
  (pkgs.writeShellApplication {
    name = "caffeinate";
    runtimeInputs = [ pkgs.gnome-session ];
    text = ''
      if (( $# == 0 )); then
        exec gnome-session-inhibit \
          --inhibit=idle \
          --inhibit=suspend \
          --reason=Caffeinate \
          --inhibit-only
      fi

      exec gnome-session-inhibit \
        --inhibit=idle \
        --inhibit=suspend \
        --reason=Caffeinate \
        "$@"
    '';
  })
  pkgs.docker
  pkgs.docker-compose
  pkgs.llvmPackages_20.clang-tools
  pkgs.llvmPackages_20.clangWithLibcAndBasicRtAndLibcxx
  (pkgs.writeShellScriptBin "pbcopy" ''
    exec ${pkgs.wl-clipboard}/bin/wl-copy "$@"
  '')
  (pkgs.writeShellScriptBin "pbpaste" ''
    exec ${pkgs.wl-clipboard}/bin/wl-paste --no-newline "$@"
  '')
  pkgs.unzip
  pkgs.xprop
]
