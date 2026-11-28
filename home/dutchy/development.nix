{ pkgs, ... }:

{
  home.packages = with pkgs; [
    (import ../../lib/dotnet-sdk.nix { inherit pkgs; })
    jdk25
    nodejs_26
    bun
    pnpm
    playwright-driver.browsers
    claude-code
    php
    php.packages.composer
    python3
  ];
}
