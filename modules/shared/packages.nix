{ pkgs }:
[
  pkgs.bottom
  (pkgs.ccache.overrideAttrs (
    pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      # FIXME: ccache tests fail on Darwin under Clang 23 (test.base, test.direct, test.hardlink).
      doCheck = false;
    }
  ))
  pkgs.cloudflared
  pkgs.cmake
  pkgs.cmake-format
  pkgs.curlFull
  pkgs.elan
  pkgs.fd
  pkgs.gh
  pkgs.gnumake
  pkgs.go
  pkgs.hyperfine
  pkgs.jq
  pkgs.jujutsu
  pkgs.kind
  pkgs.luarocks
  pkgs.ninja
  pkgs.nixd
  pkgs.nixfmt
  pkgs.nodejs_26
  pkgs.opam
  (pkgs.pnpm_11.override { nodejs-slim = pkgs.nodejs-slim_26; })
  pkgs.python314
  pkgs.qemu
  pkgs.R
  pkgs.ripgrep
  pkgs.rustup
  pkgs.tex-fmt
  pkgs.texliveFull
  pkgs.tinymist
  pkgs.tmux
  pkgs.tree-sitter
  pkgs.typst
  pkgs.uv
  pkgs.wget
  pkgs.zig
]
