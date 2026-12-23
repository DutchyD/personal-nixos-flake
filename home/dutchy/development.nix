{ pkgs, ... }:

{
  home.packages = with pkgs; [
    (import ../../lib/dotnet-sdk.nix { inherit pkgs; })
    (import ../../lib/rust-toolchain.nix { inherit pkgs; })
    # Provides the cc linker that rustc calls.
    gcc
    jdk25
    nodejs_26
    bun
    pnpm
    claude-code
    python3
  ];
}
