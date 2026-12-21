{ pkgs, ... }:

{
  home.packages = with pkgs; [
    (import ../../lib/dotnet-sdk.nix { inherit pkgs; })
    jdk25
    nodejs_26
    bun
    pnpm
    claude-code
    python3
  ];
}
