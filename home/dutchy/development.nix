{ pkgs, ... }:

{
  home.packages = with pkgs; [
    (import ../../lib/dotnet-sdk.nix { inherit pkgs; })
    jdk25
    nodejs
    bun
    pnpm
    playwright-driver.browsers
    claude-code
  ];
}
